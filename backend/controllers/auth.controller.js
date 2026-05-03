const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { sendTokenResponse, generateToken } = require('../middleware/auth.middleware');

const prisma = new PrismaClient();

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Register user (Patient/Doctor/Pharmacist)
// @route   POST /api/auth/register
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.register = async (req, res) => {
  try {
    const { email, password, fullName, mobile, role, gender, dateOfBirth, language, doctorDetails } = req.body;
    
    // Validation
    if (!email || !password || !fullName || !mobile || !role) {
      return res.status(400).json({
        success: false,
        message: 'Please provide all required fields'
      });
    }
    
    // Check if user already exists
    const existingUser = await prisma.user.findUnique({ 
      where: { email } 
    });
    
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'User with this email already exists'
      });
    }
    
    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);
    
    // Prepare user data
    const userData = {
      email,
      password: hashedPassword,
      fullName,
      mobile,
      role: role.toUpperCase(),
      language: language?.toUpperCase() || 'ENGLISH'
    };
    
    // Add optional fields
    if (gender) userData.gender = gender.toUpperCase();
    if (dateOfBirth) userData.dateOfBirth = new Date(dateOfBirth);
    
    // Create user (and doctor profile if doctor)
    let user;
    if (role.toUpperCase() === 'DOCTOR' && doctorDetails) {
      user = await prisma.user.create({
        data: {
          ...userData,
          doctorProfile: {
            create: {
              registrationNumber: doctorDetails.registrationNumber || 'TEMP' + Date.now(),
              medicalCouncil: doctorDetails.medicalCouncil || 'Not Specified',
              degree: doctorDetails.degree || 'MBBS',
              specialization: doctorDetails.specialization || 'GENERAL_MEDICINE',
              experience: doctorDetails.experience || 'ZERO_TO_TWO',
              licenseExpiryDate: doctorDetails.licenseExpiry ? new Date(doctorDetails.licenseExpiry) : new Date(Date.now() + 365*24*60*60*1000),
              hospitalName: doctorDetails.hospitalName || 'Not Specified',
              hospitalAddress: doctorDetails.address || 'Not Specified',
              city: doctorDetails.city || 'Not Specified',
              state: doctorDetails.state || 'Not Specified',
              pincode: doctorDetails.pincode || '000000',
              workStartTime: doctorDetails.workStart || '09:00',
              workEndTime: doctorDetails.workEnd || '18:00',
            }
          }
        },
        include: { doctorProfile: true }
      });
    } else {
      user = await prisma.user.create({
        data: userData
      });
    }
    
    sendTokenResponse(user, 201, res, 'User registered successfully');
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({
      success: false,
      message: 'Error registering user',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Login user
// @route   POST /api/auth/login
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;
    
    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide email and password'
      });
    }
    
    // Find user
    const user = await prisma.user.findUnique({ 
      where: { email },
      include: { doctorProfile: true }
    });
    
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }
    
    // Check if user is blocked
    if (user.isBlocked) {
      return res.status(403).json({
        success: false,
        message: 'Your account has been blocked. Please contact support.'
      });
    }
    
    // Check password
    const isPasswordMatch = await bcrypt.compare(password, user.password);
    
    if (!isPasswordMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials'
      });
    }
    
    // Update last login
    await prisma.user.update({
      where: { id: user.id },
      data: { lastLogin: new Date() }
    });
    
    sendTokenResponse(user, 200, res, 'Login successful');
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Error logging in',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Get current logged in user
// @route   GET /api/auth/me
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.getMe = async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user.id },
      include: { doctorProfile: true }
    });
    
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }
    
    // Remove password from response
    const { password, ...userWithoutPassword } = user;
    
    res.status(200).json({
      success: true,
      user: userWithoutPassword
    });
  } catch (error) {
    console.error('Get me error:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching user data',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Update user profile
// @route   PUT /api/auth/update-profile
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.updateProfile = async (req, res) => {
  try {
    const fieldsToUpdate = {};
    
    if (req.body.fullName) fieldsToUpdate.fullName = req.body.fullName;
    if (req.body.mobile) fieldsToUpdate.mobile = req.body.mobile;
    if (req.body.gender) fieldsToUpdate.gender = req.body.gender.toUpperCase();
    if (req.body.dateOfBirth) fieldsToUpdate.dateOfBirth = new Date(req.body.dateOfBirth);
    if (req.body.language) fieldsToUpdate.language = req.body.language.toUpperCase();
    if (req.body.profilePhoto) fieldsToUpdate.profilePhoto = req.body.profilePhoto;
    
    const user = await prisma.user.update({
      where: { id: req.user.id },
      data: fieldsToUpdate,
      include: { doctorProfile: true }
    });
    
    const { password, ...userWithoutPassword } = user;
    
    res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      user: userWithoutPassword
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating profile',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Change password
// @route   PUT /api/auth/change-password
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    
    if (!currentPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Please provide current and new password'
      });
    }
    
    const user = await prisma.user.findUnique({
      where: { id: req.user.id }
    });
    
    // Check current password
    const isMatch = await bcrypt.compare(currentPassword, user.password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Current password is incorrect'
      });
    }
    
    // Hash new password
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    
    // Update password
    await prisma.user.update({
      where: { id: req.user.id },
      data: { password: hashedPassword }
    });
    
    res.status(200).json({
      success: true,
      message: 'Password changed successfully'
    });
  } catch (error) {
    console.error('Change password error:', error);
    res.status(500).json({
      success: false,
      message: 'Error changing password',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Logout user
// @route   POST /api/auth/logout
// @access  Private
// ═══════════════════════════════════════════════════════════════════════════
exports.logout = async (req, res) => {
  try {
    // In JWT, we don't need to do anything server-side
    // Client should remove the token
    res.status(200).json({
      success: true,
      message: 'Logged out successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error logging out'
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Forgot password - send reset token
// @route   POST /api/auth/forgot-password
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;
    
    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found with this email'
      });
    }
    
    // Generate reset token (simplified - in production, use crypto)
    const resetToken = generateToken(user.id);
    
    // TODO: Send email with reset link
    // For now, just return the token
    res.status(200).json({
      success: true,
      message: 'Password reset link sent to your email',
      resetToken // Remove this in production
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error in forgot password',
      error: error.message
    });
  }
};

// ═══════════════════════════════════════════════════════════════════════════
// @desc    Reset password
// @route   POST /api/auth/reset-password/:token
// @access  Public
// ═══════════════════════════════════════════════════════════════════════════
exports.resetPassword = async (req, res) => {
  try {
    const { newPassword } = req.body;
    const { token } = req.params;
    
    if (!newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Please provide new password'
      });
    }
    
    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Hash new password
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    
    // Update password
    await prisma.user.update({
      where: { id: decoded.id },
      data: { password: hashedPassword }
    });
    
    res.status(200).json({
      success: true,
      message: 'Password reset successfully'
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: 'Invalid or expired token',
      error: error.message
    });
  }
};
