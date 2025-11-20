const express = require('express');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

// POST API to calculate EMI
app.post('/calculateEMI', (req, res) => {
    const { principal, rate, tenure } = req.body;
    const r = rate / (12 * 100);
    const emi = (principal * r * Math.pow(1 + r, tenure)) / (Math.pow(1 + r, tenure) - 1);
    res.json({ emi: parseFloat(emi.toFixed(2)) });
});

app.listen(3000, () => console.log('Backend running on port 3000'));
