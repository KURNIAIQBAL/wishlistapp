const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');
const multer = require('multer');
const { v4: uuidv4 } = require('uuid');
const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;
const uploadDir = path.join(__dirname, 'uploads');

if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, uploadDir),
  filename: (_, file, cb) => {
    const extension = path.extname(file.originalname) || '';
    const safeName = `${Date.now()}-${uuidv4()}${extension}`;
    cb(null, safeName);
  },
});

const upload = multer({ storage, limits: { fileSize: 10 * 1024 * 1024 } });

async function ensureWishlistTable() {
  await db.query(`
    CREATE TABLE IF NOT EXISTS wishlists (
      id UUID PRIMARY KEY,
      user_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category TEXT DEFAULT 'Umum',
      target_amount NUMERIC DEFAULT 0,
      current_amount NUMERIC DEFAULT 0,
      image_path TEXT,
      audio_path TEXT,
      created_at TIMESTAMPTZ DEFAULT NOW()
    )
  `);

  const columnsResult = await db.query(
    "SELECT column_name FROM information_schema.columns WHERE table_name = 'wishlists'"
  );
  const columns = new Set(columnsResult.rows.map((row) => row.column_name));

  if (!columns.has('image_path')) {
    await db.query('ALTER TABLE wishlists ADD COLUMN image_path TEXT');
  }

  if (!columns.has('audio_path')) {
    await db.query('ALTER TABLE wishlists ADD COLUMN audio_path TEXT');
  }
}

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(uploadDir));

app.get('/', (req, res) => {
  res.json({ message: 'API Wishlist Backend Berjalan Normal!' });
});

app.get('/api/wishlists/:userId', async (req, res) => {
  try {
    await ensureWishlistTable();
    const { userId } = req.params;
    const result = await db.query(
      'SELECT * FROM wishlists WHERE user_id = $1 ORDER BY created_at DESC',
      [userId]
    );
    res.json({ success: true, data: result.rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

app.post('/api/wishlists', upload.fields([{ name: 'image', maxCount: 1 }, { name: 'audio', maxCount: 1 }]), async (req, res) => {
  try {
    console.log('POST /api/wishlists body:', req.body);
    console.log('POST /api/wishlists files:', req.files);

    await ensureWishlistTable();
    const { user_id, title, category, target_amount } = req.body;
    const imageFile = req.files?.image?.[0];
    const audioFile = req.files?.audio?.[0];
    const imagePath = imageFile ? `/uploads/${imageFile.filename}` : (req.body.image_path || null);
    const audioPath = audioFile ? `/uploads/${audioFile.filename}` : (req.body.audio_path || null);

    console.log('imagePath:', imagePath);
    console.log('audioPath:', audioPath);

    const result = await db.query(
      `INSERT INTO wishlists (id, user_id, title, category, target_amount, current_amount, image_path, audio_path)
       VALUES ($1, $2, $3, $4, $5, 0, $6, $7) RETURNING *`,
      [uuidv4(), user_id, title, category || 'Umum', Number(target_amount || 0), imagePath, audioPath]
    );

    res.status(201).json({ success: true, data: result.rows[0] });
  } catch (err) {
    console.error('POST /api/wishlists ERROR:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

app.patch('/api/wishlists/:id', upload.fields([{ name: 'image', maxCount: 1 }, { name: 'audio', maxCount: 1 }]), async (req, res) => {
  try {
    console.log('PATCH /api/wishlists body:', req.body);
    console.log('PATCH /api/wishlists files:', req.files);

    await ensureWishlistTable();
    const { id } = req.params;
    const { title, category, target_amount, clear_image, clear_audio } = req.body;
    const imageFile = req.files?.image?.[0];
    const audioFile = req.files?.audio?.[0];

    let imagePath = req.body.image_path;
    if (imageFile) {
      imagePath = `/uploads/${imageFile.filename}`;
    }

    let audioPath = req.body.audio_path;
    if (audioFile) {
      audioPath = `/uploads/${audioFile.filename}`;
    }

    if (clear_image === 'true' || clear_image === true) {
      imagePath = null;
    }

    if (clear_audio === 'true' || clear_audio === true) {
      audioPath = null;
    }

    const fields = [];
    const values = [];
    let index = 1;

    if (title !== undefined) {
      fields.push(`title = $${index++}`); values.push(title);
    }
    if (category !== undefined) {
      fields.push(`category = $${index++}`); values.push(category || 'Umum');
    }
    if (target_amount !== undefined) {
      fields.push(`target_amount = $${index++}`); values.push(Number(target_amount));
    }
    if (imagePath !== undefined) {
      fields.push(`image_path = $${index++}`); values.push(imagePath || null);
    }
    if (audioPath !== undefined) {
      fields.push(`audio_path = $${index++}`); values.push(audioPath || null);
    }

    if (fields.length === 0) {
      return res.status(400).json({ success: false, error: 'Tidak ada field yang diperbarui' });
    }

    values.push(id);
    const result = await db.query(
      `UPDATE wishlists SET ${fields.join(', ')} WHERE id = $${index} RETURNING *`,
      values
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Wishlist tidak ditemukan' });
    }

    res.json({ success: true, data: result.rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

app.delete('/api/wishlists/:id', async (req, res) => {
  try {
    await ensureWishlistTable();
    const { id } = req.params;
    const result = await db.query('DELETE FROM wishlists WHERE id = $1 RETURNING *', [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Wishlist tidak ditemukan' });
    }

    res.json({ success: true, data: result.rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

app.patch('/api/wishlists/:id/add-savings', async (req, res) => {
  try {
    await ensureWishlistTable();
    const { id } = req.params;
    const { amount } = req.body;
    const result = await db.query(
      'UPDATE wishlists SET current_amount = current_amount + $1 WHERE id = $2 RETURNING *',
      [Number(amount || 0), id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Wishlist tidak ditemukan' });
    }

    res.json({ success: true, data: result.rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`🚀 Server berjalan di http://localhost:${PORT}`);
});