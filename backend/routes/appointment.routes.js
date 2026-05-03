const express = require('express');
const router = express.Router();
const appointmentController = require('../controllers/appointment.controller');
const { protect } = require('../middleware/auth.middleware');

// All routes require authentication
router.use(protect);

// Patient routes
router.post('/', appointmentController.bookAppointment);
router.get('/my', appointmentController.getMyAppointments);
router.get('/:id', appointmentController.getAppointmentById);
router.put('/:id/cancel', appointmentController.cancelAppointment);

// Patient can update their notes
router.put('/:id/notes', appointmentController.updatePatientNotes);

module.exports = router;
