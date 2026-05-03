const jwt = require('jsonwebtoken');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

// ══════════════════════════════════════════════════════════════════════════
// MIDDLEWARE: Protect routes - verify JWT token
// ══════════════════════════════════════════════════════════════════════════
exports.protect = async (req, res, next) => {
  try {
    let token;
    
    // Get token from header
    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
    }
    
    if (!token) {
      return res.status(401).json({
        success: false,
        message: 'Not authorized - No token provided'
      });
    }
    
    try {
      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      
      // Get user from token
      const user = await prisma.user.findUnique({
        where: { id: decoded.id },
        include: { doctorProfile: true }
      });
      
      if (!user) {
        return res.status(401).json({
          success: false,
          message: 'User not found'
        });
      }
      
      if (user.isBlocked) {
        return res.status(403).json({
          success: false,
          message: 'Your account has been blocked'
        });
      }
      
      // Remove password before attaching to request
      const { password: _, ...userWithoutPassword } = user;
      req.user = userWithoutPassword;
      
      next();
    } catch (error) {
      return res.status(401).json({
        success: false,
        message: 'Not authorized - Invalid token'
      });
    }
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Server error in authentication'
    });
  }
};

// ══════════════════════════════════════════════════════════════════════════
// MIDDLEWARE: Authorize roles
// ══════════════════════════════════════════════════════════════════════════
exports.authorize = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: `Role '${req.user.role}' is not authorized to access this route`
      });
    }
    next();
  };
};

// ══════════════════════════════════════════════════════════════════════════
// UTILITY: Generate JWT Token
// ══════════════════════════════════════════════════════════════════════════
exports.generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRE || '7d'
  });
};

// ══════════════════════════════════════════════════════════════════════════
// UTILITY: Send token response
// ══════════════════════════════════════════════════════════════════════════
exports.sendTokenResponse = (user, statusCode, res, message = 'Success') => {
  const token = exports.generateToken(user.id);
  
  res.status(statusCode).json({
    success: true,
    message,
    token,
    user: {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      mobile: user.mobile,
      role: user.role,
      gender: user.gender,
      dateOfBirth: user.dateOfBirth,
      profilePhoto: user.profilePhoto,
      language: user.language,
      isEmailVerified: user.isEmailVerified,
      isPhoneVerified: user.isPhoneVerified
    }
  });
};
