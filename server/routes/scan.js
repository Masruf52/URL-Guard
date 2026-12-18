const express = require('express');
const router = express.Router();
const { handleScanRequest } = require('../controllers/scanController');

router.post('/scan', handleScanRequest);

module.exports = router;
