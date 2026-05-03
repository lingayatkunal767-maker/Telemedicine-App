const express = require('express');
const router = express.Router();
const medicineController = require('../controllers/medicine.controller');
const { protect } = require('../middleware/auth.middleware');

// Public routes
router.get('/', medicineController.getAllMedicines);
router.get('/search', medicineController.searchMedicines);
router.get('/:id', medicineController.getMedicineById);

module.exports = router;
