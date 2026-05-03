const mongoose = require('mongoose');

const appointmentSchema = new mongoose.Schema({
  // Patient Info
  patientId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  patientName: {
    type: String,
    required: true
  },
  patientAge: {
    type: String,
    required: true
  },
  patientGender: {
    type: String,
    enum: ['Male', 'Female', 'Other'],
    required: true
  },
  
  // Doctor Info
  doctorId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Doctor',
    required: true
  },
  doctorName: {
    type: String,
    required: true
  },
  specialty: {
    type: String,
    required: true
  },
  
  // Appointment Details
  appointmentDate: {
    type: Date,
    required: true
  },
  timeSlot: {
    start: {
      type: String,
      required: true
    },
    end: {
      type: String,
      required: true
    }
  },
  
  // Type of consultation
  consultationType: {
    type: String,
    enum: ['in-person', 'video', 'audio'],
    default: 'in-person'
  },
  
  // Problem/Symptoms
  chiefComplaint: {
    type: String,
    required: [true, 'Please describe the problem']
  },
  symptoms: [String],
  
  // Status
  status: {
    type: String,
    enum: ['pending', 'confirmed', 'completed', 'cancelled', 'no-show'],
    default: 'pending'
  },
  
  // Prescription (filled after consultation)
  prescription: {
    diagnosis: String,
    medicines: [{
      name: String,
      dosage: String,
      frequency: String,
      duration: String,
      instructions: String
    }],
    tests: [String],
    notes: String,
    followUpDate: Date
  },
  
  // Payment
  payment: {
    amount: {
      type: Number,
      required: true
    },
    status: {
      type: String,
      enum: ['pending', 'paid', 'failed', 'refunded'],
      default: 'pending'
    },
    method: {
      type: String,
      enum: ['cash', 'card', 'upi', 'wallet']
    },
    transactionId: String,
    paidAt: Date
  },
  
  // Consultation record (for video/audio calls)
  consultationRecord: {
    joinedAt: Date,
    endedAt: Date,
    duration: Number, // in minutes
    recordingUrl: String
  },
  
  // Notes
  doctorNotes: String,
  patientNotes: String,
  
  // Cancellation
  cancellationReason: String,
  cancelledBy: {
    type: String,
    enum: ['patient', 'doctor', 'admin']
  },
  cancelledAt: Date,
  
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

// Indexes for efficient queries
appointmentSchema.index({ patientId: 1, appointmentDate: -1 });
appointmentSchema.index({ doctorId: 1, appointmentDate: 1 });
appointmentSchema.index({ status: 1 });
appointmentSchema.index({ appointmentDate: 1, status: 1 });

// Virtual for appointment status display
appointmentSchema.virtual('isUpcoming').get(function() {
  return this.appointmentDate > new Date() && this.status === 'confirmed';
});

appointmentSchema.virtual('isPast').get(function() {
  return this.appointmentDate < new Date() || this.status === 'completed';
});

module.exports = mongoose.model('Appointment', appointmentSchema);
