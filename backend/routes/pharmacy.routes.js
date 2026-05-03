/**
 * Pharmacy Routes - API endpoints for pharmacy search
 */

const express = require('express');
const router = express.Router();
const pharmacyController = require('../controllers/pharmacy.controller');

/**
 * @route   GET /api/pharmacies/nearby
 * @desc    Get nearby pharmacies based on location
 * @query   latitude, longitude, radius (optional, default 3000m)
 * @access  Public (no auth required)
 */
router.get('/nearby', pharmacyController.getNearbyPharmacies);

module.exports = router;
