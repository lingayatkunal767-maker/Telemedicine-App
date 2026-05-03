const { prisma } = require('../server');

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get all verified doctors
// @route   GET /api/doctors
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.getAllDoctors = async (req, res) => {
  try {
    const { specialization, city, page = 1, limit = 10 } = req.query;
    
    const where = { 
      isVerified: true,
      verificationStatus: 'VERIFIED'
    };
    
    if (specialization) {
      where.specialization = specialization;
    }
    
    if (city) {
      where.city = {
        contains: city,
        mode: 'insensitive'
      };
    }
    
    const doctors = await prisma.doctor.findMany({
      where,
      include: {
        user: {
          select: {
            fullName: true,
            email: true,
            mobile: true,
            language: true,
            profilePhoto: true
          }
        }
      },
      take: parseInt(limit),
      skip: (parseInt(page) - 1) * parseInt(limit),
      orderBy: [
        { rating: 'desc' },
        { createdAt: 'desc' }
      ]
    });
    
    const count = await prisma.doctor.count({ where });
    
    res.status(200).json({
      success: true,
      count,
      totalPages: Math.ceil(count / limit),
      currentPage: parseInt(page),
      doctors
    });
  } catch (error) {
    console.error('Get doctors error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching doctors',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Search doctors by name or specialty
// @route   GET /api/doctors/search
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.searchDoctors = async (req, res) => {
  try {
    const { q } = req.query;
    
    if (!q) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a search query'
      });
    }
    
    const doctors = await prisma.doctor.findMany({
      where: {
        isVerified: true,
        OR: [
          {
            specialization: {
              contains: q,
              mode: 'insensitive'
            }
          },
          {
            degree: {
              contains: q,
              mode: 'insensitive'
            }
          },
          {
            user: {
              fullName: {
                contains: q,
                mode: 'insensitive'
              }
            }
          }
        ]
      },
      include: {
        user: {
          select: {
            fullName: true,
            email: true,
            mobile: true,
            profilePhoto: true
          }
        }
      },
      take: 20
    });
    
    res.status(200).json({
      success: true,
      count: doctors.length,
      doctors
    });
  } catch (error) {
    console.error('Search doctors error:', error);
    res.status(500).json({
      success: false,
      message: 'Error searching doctors',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get doctor by ID
// @route   GET /api/doctors/:id
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.getDoctorById = async (req, res) => {
  try {
    const doctor = await prisma.doctor.findUnique({
      where: { id: req.params.id },
      include: {
        user: {
          select: {
            fullName: true,
            email: true,
            mobile: true,
            language: true,
            profilePhoto: true
          }
        }
      }
    });
    
    if (!doctor) {
      return res.status(404).json({
        success: false,
        message: 'Doctor not found'
      });
    }
    
    res.status(200).json({
      success: true,
      doctor
    });
  } catch (error) {
    console.error('Get doctor error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching doctor',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Update doctor profile
// @route   PUT /api/doctors/profile
// @access  Private (Doctor only)
// ═══════════════════════════════════════════════════════════════════════════
exports.updateDoctorProfile = async (req, res) => {
  try {
    const doctor = await prisma.doctor.findUnique({
      where: { userId: req.user.id }
    });
    
    if (!doctor) {
      return res.status(404).json({
        success: false,
        message: 'Doctor profile not found'
      });
    }
    
    // Update allowed fields
    const dataToUpdate = {};
    const allowedFields = [
      'hospitalName', 
      'city', 
      'state', 
      'address', 
      'pincode',
      'consultationFees',
      'experience',
      'availableDays',
      'availableSlots',
      'bio'
    ];
    
    allowedFields.forEach(field => {
      if (req.body[field] !== undefined) {
        dataToUpdate[field] = req.body[field];
      }
    });
    
    const updatedDoctor = await prisma.doctor.update({
      where: { id: doctor.id },
      data: dataToUpdate,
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
    });
    
    res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      doctor: updatedDoctor
    });
  } catch (error) {
    console.error('Update doctor profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating profile',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get doctor's appointments
// @route   GET /api/doctors/my/appointments
// @access  Private (Doctor only)
// ═══════════════════════════════════════════════════════════════════════════
exports.getMyAppointments = async (req, res) => {
  try {
    const doctor = await prisma.doctor.findUnique({
      where: { userId: req.user.id }
    });
    
    if (!doctor) {
      return res.status(404).json({
        success: false,
        message: 'Doctor profile not found'
      });
    }
    
    const { status, startDate, endDate } = req.query;
    
    const where = { doctorId: doctor.id };
    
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
        patient: {
          select: {
            fullName: true,
            email: true,
            mobile: true,
            profilePhoto: true
          }
        }
      },
      orderBy: {
        appointmentDate: 'asc'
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
// @desc   Update appointment status
// @route   PUT /api/doctors/appointments/:id/status
// @access  Private (Doctor only)
// ═══════════════════════════════════════════════════════════════════════════
exports.updateAppointmentStatus = async (req, res) => {
  try {
    const { status, prescription, doctorNotes } = req.body;
    
    const appointment = await prisma.appointment.findUnique({
      where: { id: req.params.id }
    });
    
    if (!appointment) {
      return res.status(404).json({
        success: false,
        message: 'Appointment not found'
      });
    }
    
    // Verify doctor owns this appointment
    const doctor = await prisma.doctor.findUnique({
      where: { userId: req.user.id }
    });
    
    if (appointment.doctorId !== doctor.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to update this appointment'
      });
    }
    
    const dataToUpdate = {};
    if (status) dataToUpdate.status = status;
    if (prescription) dataToUpdate.prescription = prescription;
    if (doctorNotes) dataToUpdate.doctorNotes = doctorNotes;
    
    const updatedAppointment = await prisma.appointment.update({
      where: { id: req.params.id },
      data: dataToUpdate
    });
    
    res.status(200).json({
      success: true,
      message: 'Appointment updated successfully',
      appointment: updatedAppointment
    });
  } catch (error) {
    console.error('Update appointment error:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating appointment',
      error: error.message
    });
  }
};
