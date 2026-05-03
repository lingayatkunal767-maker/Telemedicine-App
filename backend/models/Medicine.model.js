const mongoose = require('mongoose');

const medicineSchema = new mongoose.Schema({
  // Basic Info
  name: {
    type: String,
    required: [true, 'Medicine name is required'],
    trim: true,
    index: true
  },
  genericName: {
    type: String,
    trim: true
  },
  brandName: {
    type: String,
    trim: true
  },
  
  // Category
  category: {
    type: String,
    required: true,
    enum: [
      'Antibiotic',
      'Painkiller',
      'Antiviral',
      'Antifungal',
      'Antihistamine',
      'Antipyretic',
      'Antacid',
      'Antidiabetic',
      'Antihypertensive',
      'Vitamin/Supplement',
      'Cardiac',
      'Respiratory',
      'Gastrointestinal',
      'Neurological',
      'Hormonal',
      'Other'
    ]
  },
  
  // Details
  description: String,
  uses: [String],
  sideEffects: [String],
  precautions: [String],
  contraindications: [String],
  
  // Dosage forms
  form: {
    type: String,
    enum: ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Cream', 'Ointment', 'Drops', 'Inhaler', 'Powder', 'Other'],
    required: true
  },
  strength: String, // e.g., "500mg", "5ml"
  
  // Packaging
  packaging: {
    type: String, // e.g., "10 tablets", "100ml bottle"
    default: '10 units'
  },
  
  // Pricing
  price: {
    mrp: {
      type: Number,
      required: true
    },
    sellingPrice: {
      type: Number,
      required: true
    },
    discount: {
      type: Number,
      default: 0
    }
  },
  
  // Prescription requirement
  requiresPrescription: {
    type: Boolean,
    default: true
  },
  
  // Stock
  stock: {
    quantity: {
      type: Number,
      default: 0
    },
    unit: {
      type: String,
      default: 'units'
    },
    isAvailable: {
      type: Boolean,
      default: true
    },
    lowStockThreshold: {
      type: Number,
      default: 10
    }
  },
  
  // Manufacturer
  manufacturer: {
    name: String,
    country: String
  },
  
  // Expiry tracking
  batchNumber: String,
  manufacturingDate: Date,
  expiryDate: Date,
  
  // Pharmacist who added this
  addedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  
  // Images
  images: [String],
  
  // Status
  isActive: {
    type: Boolean,
    default: true
  },
  
  // Stats
  stats: {
    totalOrders: {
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

// Indexes
medicineSchema.index({ name: 'text', genericName: 'text', brandName: 'text' });
medicineSchema.index({ category: 1, 'stock.isAvailable': 1 });
medicineSchema.index({ 'price.sellingPrice': 1 });

// Virtual for stock status
medicineSchema.virtual('stockStatus').get(function() {
  if (this.stock.quantity === 0) return 'out_of_stock';
  if (this.stock.quantity <= this.stock.lowStockThreshold) return 'low_stock';
  return 'in_stock';
});

module.exports = mongoose.model('Medicine', medicineSchema);
