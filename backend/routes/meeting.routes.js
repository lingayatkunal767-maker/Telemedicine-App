const express = require('express');
const router = express.Router();
const meetingController = require('../controllers/meeting.controller');

// ═══════════════════════════════════════════════════════════════════════════
// Meeting Routes - Video consultation meeting management
// ═══════════════════════════════════════════════════════════════════════════

/**
 * @route   POST /api/meetings
 * @desc    Create a new meeting
 * @access  Public
 */
router.post('/', meetingController.createMeeting);

/**
 * @route   GET /api/meetings/active
 * @desc    Get all active (WAITING) meetings
 * @access  Public
 */
router.get('/active', meetingController.getActiveMeetings);

/**
 * @route   GET /api/meetings
 * @desc    Get all meetings (with optional status filter)
 * @access  Public
 */
router.get('/', meetingController.getAllMeetings);

/**
 * @route   GET /api/meetings/call/:meetingId
 * @desc    Get meeting by meeting ID (ZegoCloud call ID)
 * @access  Public
 */
router.get('/call/:meetingId', meetingController.getMeetingByMeetingId);

/**
 * @route   GET /api/meetings/:id
 * @desc    Get meeting by database ID
 * @access  Public
 */
router.get('/:id', meetingController.getMeetingById);

/**
 * @route   PATCH /api/meetings/:id
 * @desc    Update meeting status
 * @access  Public
 */
router.patch('/:id', meetingController.updateMeetingStatus);

/**
 * @route   POST /api/meetings/:id/join
 * @desc    Doctor joins a meeting
 * @access  Public
 */
router.post('/:id/join', meetingController.joinMeeting);

/**
 * @route   DELETE /api/meetings/:id
 * @desc    Delete a meeting
 * @access  Public
 */
router.delete('/:id', meetingController.deleteMeeting);

module.exports = router;
