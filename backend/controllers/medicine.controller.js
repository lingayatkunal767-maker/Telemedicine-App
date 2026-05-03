const { prisma } = require('../server');

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get all medicines
// @route   GET /api/medicines
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.getAllMedicines = async (req, res) => {
  try {
    const { category, page = 1, limit = 20 } = req.query;
    
    const where = { 
      isActive: true, 
      isAvailable: true 
    };
    
    if (category) {
      where.category = category;
    }
    
    const medicines = await prisma.medicine.findMany({
      where,
      take: parseInt(limit),
      skip: (parseInt(page) - 1) * parseInt(limit),
      orderBy: {
        name: 'asc'
      }
    });
    
    const count = await prisma.medicine.count({ where });
    
    res.status(200).json({
      success: true,
      count,
      totalPages: Math.ceil(count / limit),
      currentPage: parseInt(page),
      medicines
    });
  } catch (error) {
    console.error('Get medicines error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching medicines',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Search medicines
// @route   GET /api/medicines/search
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.searchMedicines = async (req, res) => {
  try {
    const { q } = req.query;
    
    if (!q) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a search query'
      });
    }
    
    const medicines = await prisma.medicine.findMany({
      where: {
        isActive: true,
        OR: [
          {
            name: {
              contains: q,
              mode: 'insensitive'
            }
          },
          {
            manufacturer: {
              contains: q,
              mode: 'insensitive'
            }
          },
          {
            category: {
              contains: q,
              mode: 'insensitive'
            }
          }
        ]
      },
      take: 30
    });
    
    res.status(200).json({
      success: true,
      count: medicines.length,
      medicines
    });
  } catch (error) {
    console.error('Search medicines error:', error);
    res.status(500).json({
      success: false,
      message: 'Error searching medicines',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get medicine by ID
// @route   GET /api/medicines/:id
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.getMedicineById = async (req, res) => {
  try {
    const medicine = await prisma.medicine.findUnique({
      where: { id: req.params.id }
    });
    
    if (!medicine) {
      return res.status(404).json({
        success: false,
        message: 'Medicine not found'
      });
    }
    
    res.status(200).json({
      success: true,
      medicine
    });
  } catch (error) {
    console.error('Get medicine error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching medicine',
      error: error.message
    });
  }
};
