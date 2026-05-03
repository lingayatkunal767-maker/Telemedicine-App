const mongoose = require('mongoose');

const doctorSchema = new mongoose.Schema({
  // Reference to User
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  
  // Medical Credentials
  registrationNumber: {
    type: String,
    required: [true, 'Medical registration number is required'],
    unique: true,
    uppercase: true,
    trim: true
  },
  medicalCouncil: {
    type: String,
    required: [true, 'Medical council is required'],
    trim: true
  },
  degree: {
    type: String,
    required: [true, 'Degree is required'],
    enum: ['MBBS', 'MD', 'MS', 'BAMS', 'BHMS', 'BDS', 'MDS', 'DM', 'MCh', 'DNB']
  },
  specialization: {
    type: String,
    required: [true, 'Specialization is required'],
    enum: [
      'General Physician',
      'Cardiologist',
      'Neurologist',
      'Orthopedic',
      'Dermatologist',
      'Pediatrician',
      'Gynecologist',
      'Psychiatrist',
      'Ophthalmologist',
      'ENT Specialist',
      'Dentist',
      'Diabetologist',
      'Gastroenterologist',
      'Oncologist',
      'Urologist',
      'Pulmonologist',
      'Nephrologist',
      'Endocrinologist',
      'Radiologist',
      'Veterinarian'
    ]
  },
  experience: {
    type: String,
    required: true,
    enum: ['< 1 year', '1-3 years', '3-5 years', '5-10 years', '10-15 years', '15+ years']
  },
  licenseExpiryDate: {
    type: Date,
    required: [true, 'License expiry date is required']
  },
  
  // Documents
  documents: {
    license: {
      url: String,
      fileName: String,
      uploadedAt: Date
    },
    governmentId: {
      url: String,
      fileName: String,
      uploadedAt: Date
    }
  },
  
  // Practice Details
  hospital: {
    name: {
      type: String,
      required: [true, 'Hospital/clinic name is required']
    },
    address: {
      street: String,
      city: {
        type: String,
        required: true
      },
      state: {
        type: String,
        required: true
      },
      pincode: {
        type: String,
        required: true,
        match: [/^[0-9]{6}$/, 'Please enter a valid 6-digit pincode']
      }
    }
  },
  
  // Working Hours
  workingHours: {
    start: {
      type: String,
      required: true,
      default: '09:00'
    },
    end: {
      type: String,
      required: true,
      default: '18:00'
    }
  },
  
  // Availability slots (for appointments)
  availableSlots: [{
    date: Date,
    slots: [{
      startTime: String,
      endTime: String,
      isBooked: {
        type: Boolean,
        default: false
      },
      appointmentId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Appointment'
      }
    }]
  }],
  
  // Consultation fees
  consultationFee: {
    inPerson: {
      type: Number,
      default: 500
    },
    video: {
      type: Number,
      default: 400
    },
    audio: {
      type: Number,
      default: 300
    }
  },
  
  // Stats
  stats: {
    totalPatients: {
      type: Number,
      default: 0
    },
    totalAppointments: {
      type: Number,
      default: 0
    },
    rating: {
      type: Number,
      default: 0,
      min: 0,
      max: 5
    },
    totalReviews: {
      type: Number,
      default: 0
    }
  },
  
  // Verification status
  isVerified: {
    type: Boolean,
    default: false
  },
  verificationStatus: {
    type: String,
    enum: ['pending', 'under_review', 'verified', 'rejected'],
    default: 'pending'
  },
  verificationNotes: String,
  verifiedAt: Date,
  verifiedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  
  // Timestamps
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: true
});

// Index for efficient queries
doctorSchema.index({ specialization: 1, 'hospital.address.city': 1 });
doctorSchema.index({ isVerified: 1, verificationStatus: 1 });
doctorSchema.index({ 'stats.rating': -1 });

module.exports = mongoose.model('Doctor', doctorSchema);
