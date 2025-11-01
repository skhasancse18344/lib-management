// server.js (Node.js/Express Backend)

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'LAB_MANAGEMENT_SECRET_KEY';

// Middleware
app.use(cors()); // CORS enable kora hoilo jate frontend theke API call kora jay
app.use(express.json());

// MySQL Connection Pool (db.sql theke toiri kora database er shathe connect hobe)
const pool = mysql.createPool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

// Middleware for authentication (prottek shukkhito API call e token check korbe)
const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (token == null) return res.sendStatus(401); // 401: Unauthorized

    jwt.verify(token, JWT_SECRET, (err, user) => {
        if (err) return res.sendStatus(403); // 403: Forbidden (Invalid token)
        req.user = user;
        next();
    });
};

// Helper: Only allow admin users for certain actions
function requireAdmin(req, res, next) {
    if (req.user && req.user.role === 'admin') {
        return next();
    }
    return res.status(403).json({ message: 'Forbidden: Admins only' });
}

// --- User Management APIs ---
// Get all users (admin only)
app.get('/api/users', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const [users] = await pool.query('SELECT id, name, email, role FROM users');
        res.json(users);
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Register new user (admin only)
app.post('/api/users', authenticateToken, requireAdmin, async (req, res) => {
    const { name, email, password, role } = req.body;
    if (!name || !email || !password || !role) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    if (!['admin', 'user'].includes(role)) {
        return res.status(400).json({ message: 'Invalid role' });
    }
    try {
        // Check for duplicate email
        const [exists] = await pool.query('SELECT id FROM users WHERE email = ?', [email]);
        if (exists.length > 0) {
            return res.status(409).json({ message: 'Email already exists' });
        }
        const password_hash = bcrypt.hashSync(password, 10);
        await pool.query(
            'INSERT INTO users (name, email, password_hash, role) VALUES (?, ?, ?, ?)',
            [name, email, password_hash, role]
        );
        res.json({ message: 'User registered successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});


// ----------------------------------------------------------------------
// 🔑 API 1: /api/login (index.html er jonno)
// ----------------------------------------------------------------------
app.post('/api/login', async (req, res) => {
    const { email, password } = req.body;

    // Database theke user khoja
    const [users] = await pool.query('SELECT id, email, password_hash, role FROM users WHERE email = ?', [email]);
    if (users.length === 0) return res.status(401).json({ message: 'Invalid credentials' });

    const user = users[0];
    // Password check kora (admin123)mu
    if (bcrypt.compareSync(password, user.password_hash)) {
        const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, JWT_SECRET, { expiresIn: '1h' });
        return res.json({ message: 'Login successful', token: token, user: { email: user.email, role: user.role } });
    } else {
        res.status(401).json({ message: 'Invalid credentials' });
    }
});

// ----------------------------------------------------------------------
// 📊 API 2 & 3: DASHBOARD STATS & FLOORS (dashboard.html er jonno)
// ----------------------------------------------------------------------
app.get('/api/dashboard/stats', authenticateToken, async (req, res) => {
    try {
        const [totalPcs] = await pool.query('SELECT COUNT(*) AS count FROM pcs');
        const [totalLabs] = await pool.query('SELECT COUNT(*) AS count FROM labs');
        const [totalFloors] = await pool.query('SELECT COUNT(*) AS count FROM floors');
        const [totalProblems] = await pool.query("SELECT COUNT(*) AS count FROM problems WHERE status = 'Open'");

        res.json({
            totalPcs: totalPcs[0].count,
            totalLabs: totalLabs[0].count,
            totalFloors: totalFloors[0].count,
            activeProblems: totalProblems[0].count
        });
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});

app.get('/api/dashboard/floors', authenticateToken, async (req, res) => {
    try {
        const query = `
            SELECT
                f.id AS floor_id,
                f.name AS floor_name,
                COUNT(DISTINCT l.id) AS total_labs,
                COUNT(p.id) AS total_pcs,
                SUM(CASE WHEN p.status = 'Problem' THEN 1 ELSE 0 END) AS problem_pcs
            FROM floors f
            LEFT JOIN labs l ON f.id = l.floor_id
            LEFT JOIN pcs p ON l.id = p.lab_id
            GROUP BY f.id, f.name
            ORDER BY f.id;
        `;
        const [floors] = await pool.query(query);
        res.json(floors);
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});

// ----- FLOORS API -----
app.get('/api/floors', authenticateToken, async (req, res) => {
    try {
        const [floors] = await pool.query('SELECT id, name, description FROM floors ORDER BY id');
        res.json(floors);
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});
app.post('/api/floors', authenticateToken, requireAdmin, async (req, res) => {
    const { name, description } = req.body;
    if (!name || !description) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    try {
        await pool.query('INSERT INTO floors (name, description) VALUES (?, ?)', [name, description]);
        res.json({ message: 'Floor added successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Update floor (admin only)
app.put('/api/floors/:id', authenticateToken, requireAdmin, async (req, res) => {
    const { id } = req.params;
    const { name, description } = req.body;
    if (!name || !description) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    try {
        const [result] = await pool.query(
            'UPDATE floors SET name = ?, description = ? WHERE id = ?',
            [name, description, id]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ message: 'Floor not found' });
        }
        res.json({ message: 'Floor updated successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Delete floor (admin only)
app.delete('/api/floors/:id', authenticateToken, requireAdmin, async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await pool.query('DELETE FROM floors WHERE id = ?', [id]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ message: 'Floor not found' });
        }
        res.json({ message: 'Floor deleted successfully' });
    } catch (error) {
        // Likely foreign key constraint (labs referencing this floor)
        if (error && error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({ message: 'Cannot delete floor: labs are linked to it' });
        }
        res.status(500).json({ message: 'Server error' });
    }
});

// ----- LABS API -----
app.get('/api/labs', authenticateToken, async (req, res) => {
    try {
        const [labs] = await pool.query(`
            SELECT l.id, l.name, l.capacity, f.name AS floor_name
            FROM labs l
            JOIN floors f ON l.floor_id = f.id
            ORDER BY l.id
        `);
        res.json(labs);
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});
app.post('/api/labs', authenticateToken, requireAdmin, async (req, res) => {
    const { name, floor_id, capacity } = req.body;
    if (!name || !floor_id || !capacity) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    try {
        await pool.query(
            'INSERT INTO labs (name, floor_id, capacity) VALUES (?, ?, ?)',
            [name, floor_id, capacity]
        );
        res.json({ message: 'Lab added successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Update lab (admin only)
app.put('/api/labs/:id', authenticateToken, requireAdmin, async (req, res) => {
    const { id } = req.params;
    const { name, floor_id, capacity } = req.body;
    if (!name || !floor_id || !capacity) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    try {
        const [result] = await pool.query(
            'UPDATE labs SET name = ?, floor_id = ?, capacity = ? WHERE id = ?',
            [name, floor_id, capacity, id]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ message: 'Lab not found' });
        }
        res.json({ message: 'Lab updated successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Delete lab (admin only)
app.delete('/api/labs/:id', authenticateToken, requireAdmin, async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await pool.query('DELETE FROM labs WHERE id = ?', [id]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ message: 'Lab not found' });
        }
        res.json({ message: 'Lab deleted successfully' });
    } catch (error) {
        // Likely foreign key constraint (pcs referencing this lab)
        if (error && error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({ message: 'Cannot delete lab: PCs are linked to it' });
        }
        res.status(500).json({ message: 'Server error' });
    }
});

// ----- PCS API -----
app.get('/api/pcs', authenticateToken, async (req, res) => {
    try {
        const [pcs] = await pool.query(`
            SELECT p.id, p.pc_name, l.name AS lab_name, f.name AS floor_name, p.processor, p.memory, p.storage, p.os, p.status
            FROM pcs p
            JOIN labs l ON p.lab_id = l.id
            JOIN floors f ON l.floor_id = f.id
            ORDER BY p.id
        `);
        res.json(pcs);
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});
app.post('/api/pcs', authenticateToken, requireAdmin, async (req, res) => {
    const { pc_name, lab_id, processor, memory, storage, os, status } = req.body;
    if (!pc_name || !lab_id || !processor || !memory || !storage || !os || !status) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    try {
        await pool.query(`
            INSERT INTO pcs (pc_name, lab_id, processor, memory, storage, os, status)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        `, [pc_name, lab_id, processor, memory, storage, os, status]);
        res.json({ message: 'PC registered successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// ----------------------------------------------------------------------
// 🧪 API 4: LABS BY FLOOR (labs.html er jonno)
// ----------------------------------------------------------------------
app.get('/api/labs/floor/:floorId', authenticateToken, async (req, res) => {
    const floorId = req.params.floorId;
    try {
        const [floor] = await pool.query('SELECT name FROM floors WHERE id = ?', [floorId]);
        if (floor.length === 0) return res.status(404).json({ message: 'Floor not found' });

        const query = `
            SELECT
                l.id AS lab_id,
                l.name AS lab_name,
                COUNT(p.id) AS total_pcs,
                SUM(CASE WHEN p.status = 'Problem' THEN 1 ELSE 0 END) AS problem_pcs
            FROM labs l
            LEFT JOIN pcs p ON l.id = p.lab_id
            WHERE l.floor_id = ?
            GROUP BY l.id, l.name;
        `;
        const [labs] = await pool.query(query, [floorId]);
        res.json({ floorName: floor[0].name, labs: labs });
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});

// ----------------------------------------------------------------------
// 💻 API 5: PCS BY LAB (pcs.html er jonno)
// ----------------------------------------------------------------------
app.get('/api/pcs/lab/:labId', authenticateToken, async (req, res) => {
    const labId = req.params.labId;
    try {
        const query = `
            SELECT
                p.id AS pc_id, p.pc_name, p.status
            FROM pcs p
            WHERE p.lab_id = ?
            ORDER BY p.pc_name;
        `;
        const [pcs] = await pool.query(query, [labId]);

        // Lab Name fetch kora
        const [labInfo] = await pool.query('SELECT l.name as lab_name, f.name as floor_name, f.id as floor_id FROM labs l JOIN floors f ON l.floor_id = f.id WHERE l.id = ?', [labId]);
        
        res.json({
            lab: labInfo[0],
            pcs: pcs
        });
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});

// ----------------------------------------------------------------------
// 🔍 API 6: PC DETAILS (pc-details.html er jonno)
// ----------------------------------------------------------------------
app.get('/api/pcs/details/:pcId', authenticateToken, async (req, res) => {
    const pcId = req.params.pcId;
    try {
        const [pcDetails] = await pool.query(`
            SELECT
                p.id AS pc_id, p.pc_name, p.status, p.processor, p.memory, p.storage, p.os, p.last_maintenance,
                l.name AS lab_name, f.name AS floor_name, f.id AS floor_id, l.id AS lab_id
            FROM pcs p
            JOIN labs l ON p.lab_id = l.id
            JOIN floors f ON l.floor_id = f.id
            WHERE p.id = ?
        `, [pcId]);

        if (pcDetails.length === 0) return res.status(404).json({ message: 'PC not found' });

        const [activeProblems] = await pool.query(`
            SELECT id, description, severity, reported_date
            FROM problems
            WHERE pc_id = ? AND status = 'Open'
            ORDER BY reported_date DESC
        `, [pcId]);

        res.json({
            details: pcDetails[0],
            problems: activeProblems
        });
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});


// ----------------------------------------------------------------------
// ⚠️ API 7: ACTIVE PROBLEMS (problems.html er jonno)
// ----------------------------------------------------------------------
app.get('/api/problems', authenticateToken, async (req, res) => {
    try {
        const query = `
            SELECT
                pr.id, pr.description, pr.severity, pr.reported_date,
                p.pc_name, p.id AS pc_id,
                l.name AS lab_name,
                f.name AS floor_name
            FROM problems pr
            JOIN pcs p ON pr.pc_id = p.id
            JOIN labs l ON p.lab_id = l.id
            JOIN floors f ON l.floor_id = f.id
            WHERE pr.status = 'Open'
            ORDER BY pr.reported_date DESC;
        `;
        const [problems] = await pool.query(query);
        res.json(problems);
    } catch (error) { res.status(500).json({ message: 'Server error' }); }
});

// Get single problem by ID (to derive pc_id)
app.get('/api/problems/:problemId', authenticateToken, async (req, res) => {
    const { problemId } = req.params;
    try {
        const [rows] = await pool.query(`
            SELECT pr.id, pr.pc_id, pr.description, pr.severity, pr.status, pr.reported_date,
                   p.pc_name, l.name AS lab_name, f.name AS floor_name
            FROM problems pr
            JOIN pcs p ON pr.pc_id = p.id
            JOIN labs l ON p.lab_id = l.id
            JOIN floors f ON l.floor_id = f.id
            WHERE pr.id = ?
        `, [problemId]);
        if (!rows.length) return res.status(404).json({ message: 'Problem not found' });
        res.json(rows[0]);
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Report (create) a new problem (any logged-in user)
app.post('/api/problems', authenticateToken, async (req, res) => {
    const { pc_id, description, severity } = req.body;
    if (!pc_id || !description || !severity) {
        return res.status(400).json({ message: 'Missing required fields' });
    }
    if (!['Low','Medium','High','Critical'].includes(severity)) {
        return res.status(400).json({ message: 'Severity must be one of Low, Medium, High, Critical' });
    }
    try {
        await pool.query(
            'INSERT INTO problems (pc_id, description, severity, status) VALUES (?, ?, ?, ?)',
            [pc_id, description, severity, 'Open']
        );
        res.json({ message: 'Problem created successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Resolve all open problems for a PC (admin only)
app.patch('/api/problems/resolve/pc/:pcId', authenticateToken, requireAdmin, async (req, res) => {
    const { pcId } = req.params;
    try {
        const [result] = await pool.query(
            "UPDATE problems SET status='Resolved', resolved_date=NOW() WHERE pc_id = ? AND status = 'Open'",
            [pcId]
        );
        res.json({ message: 'Problems resolved', affected: result.affectedRows });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});


// ----------------------------------------------------------------------
// সার্ভার চালু করা
// ----------------------------------------------------------------------
app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${3000}`);
    console.log('API Endpoints are ready!');
});