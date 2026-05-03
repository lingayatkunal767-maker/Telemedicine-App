const { prisma } = require('../server');

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Book an appointment
// @route   POST /api/appointments
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.bookAppointment = async (req, res) => {
  try {
    const {
      doctorId,
      appointmentDate,
      timeSlot,
      patientName,
      patientAge,
      patientGender,
      chiefComplaint,
      symptoms,
      consultationType
    } = req.body;
    
    // Validation
    if (!doctorId || !appointmentDate || !timeSlot || !patientName || !chiefComplaint) {
      return res.status(400).json({
        success: false,
        message: 'Please provide all required fields'
      });
    }
    
    // Get doctor details
    const doctor = await prisma.doctor.findUnique({
      where: { id: doctorId },
      include: {
        user: {
          select: { fullName: true }
        }
      }
    });
    
    if (!doctor) {
      return res.status(404).json({
        success: false,
        message: 'Doctor not found'
      });
    }
    
    if (!doctor.isVerified) {
      return res.status(400).json({
        success: false,
        message: 'This doctor is not verified yet'
      });
    }
    
    // Check if slot is available (simplified - in production, implement proper slot management)
    const existingAppointment = await prisma.appointment.findFirst({
      where: {
        doctorId,
        appointmentDate: new Date(appointmentDate),
        timeSlot: timeSlot.start,
        status: {
          in: ['PENDING', 'CONFIRMED']
        }
      }
    });
    
    if (existingAppointment) {
      return res.status(400).json({
        success: false,
        message: 'This time slot is already booked'
      });
    }
    
    // Determine consultation fee
    const amount = doctor.consultationFees || 500.0;
    
    // Create appointment
    const appointment = await prisma.appointment.create({
      data: {
        patientId: req.user.id,
        doctorId: doctor.id,
        appointmentDate: new Date(appointmentDate),
        timeSlot: timeSlot.start,
        consultationType: consultationType || 'IN_PERSON',
        symptoms,
        chiefComplaint,
        status: 'PENDING',
        paymentAmount: amount,
        paymentStatus: 'PENDING'
      },
      include: {
        doctor: {
          include: {
            user: {
              select: {
                fullName: true,
                email: true,
                mobile: true
              }
            }
          }
        }
      }
    });
    
    // Update doctor stats
    await prisma.doctor.update({
      where: { id: doctor.id },
      data: {
        totalAppointments: {
          increment: 1
        }
      }
    });
    
    res.status(201).json({
      success: true,
      message: 'Appointment booked successfully',
      appointment
    });
  } catch (error) {
    console.error('Book appointment error:', error);
    res.status(500).json({
      success: false,
      message: 'Error booking appointment',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get user's appointments
// @route   GET /api/appointments/my
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.getMyAppointments = async (req, res) => {
  try {
    const { status, startDate, endDate } = req.query;
    
    const where = { patientId: req.user.id };
    
    if (status) {
      where.status = status;
    }
    
    if (startDate || endDate) {
      where.appointmentDate = {};
      if (startDate) where.appointmentDate.gte = new Date(startDate);
      if (endDate) where.appointmentDate.lte = new Date(endDate);
    }
    
    const appointments = await prisma.appointment.findMany({
      where,
      include: {
        doctor: {
          include: {
            user: {
              select: {
                fullName: true,
                email: true,
                mobile: true,
                profilePhoto: true
              }
            }
          }
        }
      },
      orderBy: {
        appointmentDate: 'desc'
      }
    });
    
    res.status(200).json({
      success: true,
      count: appointments.length,
      appointments
    });
  } catch (error) {
    console.error('Get appointments error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching appointments',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get appointment by ID
// @route   GET /api/appointments/:id
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.getAppointmentById = async (req, res) => {
  try {
    const appointment = await prisma.appointment.findUnique({
      where: { id: req.params.id },
      include: {
        doctor: {
          include: {
            user: {
              select: {
                fullName: true,
                email: true,
                mobile: true
              }
            }
          }
        },
        patient: {
          select: {
            fullName: true,
            email: true,
            mobile: true,
            profilePhoto: true
          }
        }
      }
    });
    
    if (!appointment) {
      return res.status(404).json({
        success: false,
        message: 'Appointment not found'
      });
    }
    
    // Check if user is authorized to view this appointment
    if (appointment.patientId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to view this appointment'
      });
    }
    
    res.status(200).json({
      success: true,
      appointment
    });
  } catch (error) {
    console.error('Get appointment error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching appointment',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Cancel appointment
// @route   PUT /api/appointments/:id/cancel
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.cancelAppointment = async (req, res) => {
  try {
    const appointment = await prisma.appointment.findUnique({
      where: { id: req.params.id }
    });
    
    if (!appointment) {
      return res.status(404).json({
        success: false,
        message: 'Appointment not found'
      });
    }
    
    // Check if user is authorized
    if (appointment.patientId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to cancel this appointment'
      });
    }
    
    // Check if already cancelled or completed
    if (appointment.status === 'CANCELLED' || appointment.status === 'COMPLETED') {
      return res.status(400).json({
        success: false,
        message: `Cannot cancel appointment that is ${appointment.status.toLowerCase()}`
      });
    }
    
    // Update appointment
    const updatedAppointment = await prisma.appointment.update({
      where: { id: req.params.id },
      data: {
        status: 'CANCELLED',
        cancelledBy: 'PATIENT',
        cancellationReason: req.body.reason || 'Patient cancelled',
        cancelledAt: new Date()
      }
    });
    
    res.status(200).json({
      success: true,
      message: 'Appointment cancelled successfully',
      appointment: updatedAppointment
    });
  } catch (error) {
    console.error('Cancel appointment error:', error);
    res.status(500).json({
      success: false,
      message: 'Error cancelling appointment',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Update patient notes
// @route   PUT /api/appointments/:id/notes
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.updatePatientNotes = async (req, res) => {
  try {
    const appointment = await prisma.appointment.findUnique({
      where: { id: req.params.id }
    });
    
    if (!appointment) {
      return res.status(404).json({
        success: false,
        message: 'Appointment not found'
      });
    }
    
    // Check if user is authorized
    if (appointment.patientId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to update this appointment'
      });
    }
    
    const updatedAppointment = await prisma.appointment.update({
      where: { id: req.params.id },
      data: { patientNotes: req.body.notes }
    });
    
    res.status(200).json({
      success: true,
      message: 'Notes updated successfully',
      appointment: updatedAppointment
    });
  } catch (error) {
    console.error('Update notes error:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating notes',
      error: error.message
    });
  }
};
