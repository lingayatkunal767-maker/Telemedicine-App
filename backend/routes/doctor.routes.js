const express = require('express');
const router = express.Router();
const doctorController = require('../controllers/doctor.controller');
const { protect, authorize } = require('../middleware/auth.middleware');

// Public routes
router.get('/', doctorController.getAllDoctors);
router.get('/search', doctorController.searchDoctors);
router.get('/:id', doctorController.getDoctorById);

// Protected routes - Doctor only
router.use(protect);
router.use(authorize('doctor'));
router.put('/profile', doctorController.updateDoctorProfile);
router.get('/my/appointments', doctorController.getMyAppointments);
router.put('/appointments/:id/status', doctorController.updateAppointmentStatus);

module.exports = router;
