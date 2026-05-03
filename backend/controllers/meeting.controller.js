const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

// ═══════════════════════════════════════════════════════════════════════════
// Meeting Controller - Video consultation meeting management
// ═══════════════════════════════════════════════════════════════════════════

/**
 * Create a new meeting
 * POST /api/meetings
 */
exports.createMeeting = async (req, res) => {
  try {
    const { patientEmail, patientName } = req.body;

    if (!patientEmail) {
      return res.status(400).json({
        success: false,
        message: 'Patient email is required',
      });
    }

    // Generate unique meeting ID
    const meetingId = `meeting_${Date.now()}_${Math.random().toString(36).substring(2, 9)}`;

    const meeting = await prisma.meeting.create({
      data: {
        meetingId,
        patientEmail,
        patientName: patientName || patientEmail.split('@')[0],
        status: 'WAITING',
      },
    });

    console.log(`[Meeting] Created meeting ${meetingId} for patient ${patientEmail}`);

    res.status(201).json({
      success: true,
      message: 'Meeting created successfully',
      data: meeting,
    });
  } catch (error) {
    console.error('[Meeting] Error creating meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create meeting',
      error: error.message,
    });
  }
};

/**
 * Get all active meetings (WAITING status)
 * GET /api/meetings/active
 */
exports.getActiveMeetings = async (req, res) => {
  try {
    const meetings = await prisma.meeting.findMany({
      where: {
        status: 'WAITING',
      },
      orderBy: {
        createdAt: 'desc',
      },
    });

    res.json({
      success: true,
      data: meetings,
      count: meetings.length,
    });
  } catch (error) {
    console.error('[Meeting] Error fetching active meetings:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch meetings',
      error: error.message,
    });
  }
};

/**
 * Get all meetings (with optional status filter)
 * GET /api/meetings?status=WAITING
 */
exports.getAllMeetings = async (req, res) => {
  try {
    const { status } = req.query;

    const where = {};
    if (status) {
      where.status = status;
    }

    const meetings = await prisma.meeting.findMany({
      where,
      orderBy: {
        createdAt: 'desc',
      },
    });

    res.json({
      success: true,
      data: meetings,
      count: meetings.length,
    });
  } catch (error) {
    console.error('[Meeting] Error fetching meetings:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch meetings',
      error: error.message,
    });
  }
};

/**
 * Get meeting by ID
 * GET /api/meetings/:id
 */
exports.getMeetingById = async (req, res) => {
  try {
    const { id } = req.params;

    const meeting = await prisma.meeting.findUnique({
      where: { id },
    });

    if (!meeting) {
      return res.status(404).json({
        success: false,
        message: 'Meeting not found',
      });
    }

    res.json({
      success: true,
      data: meeting,
    });
  } catch (error) {
    console.error('[Meeting] Error fetching meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch meeting',
      error: error.message,
    });
  }
};

/**
 * Get meeting by meeting ID (ZegoCloud call ID)
 * GET /api/meetings/call/:meetingId
 */
exports.getMeetingByMeetingId = async (req, res) => {
  try {
    const { meetingId } = req.params;

    const meeting = await prisma.meeting.findUnique({
      where: { meetingId },
    });

    if (!meeting) {
      return res.status(404).json({
        success: false,
        message: 'Meeting not found',
      });
    }

    res.json({
      success: true,
      data: meeting,
    });
  } catch (error) {
    console.error('[Meeting] Error fetching meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch meeting',
      error: error.message,
    });
  }
};

/**
 * Update meeting status (doctor joins, ends call, etc.)
 * PATCH /api/meetings/:id
 */
exports.updateMeetingStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status, doctorId, doctorName } = req.body;

    const updateData = {};
    if (status) updateData.status = status;
    if (doctorId) updateData.doctorId = doctorId;
    if (doctorName) updateData.doctorName = doctorName;

    // Set timestamps based on status
    if (status === 'IN_PROGRESS' && !updateData.startedAt) {
      updateData.startedAt = new Date();
    }
    if (status === 'COMPLETED' || status === 'CANCELLED') {
      updateData.endedAt = new Date();
    }

    const meeting = await prisma.meeting.update({
      where: { id },
      data: updateData,
    });

    console.log(`[Meeting] Updated meeting ${meeting.meetingId} status to ${status}`);

    res.json({
      success: true,
      message: 'Meeting updated successfully',
      data: meeting,
    });
  } catch (error) {
    console.error('[Meeting] Error updating meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update meeting',
      error: error.message,
    });
  }
};

/**
 * Doctor joins a meeting
 * POST /api/meetings/:id/join
 */
exports.joinMeeting = async (req, res) => {
  try {
    const { id } = req.params;
    const { doctorId, doctorName } = req.body;

    const meeting = await prisma.meeting.update({
      where: { id },
      data: {
        status: 'IN_PROGRESS',
        doctorId,
        doctorName,
        startedAt: new Date(),
      },
    });

    console.log(`[Meeting] Doctor ${doctorName} joined meeting ${meeting.meetingId}`);

    res.json({
      success: true,
      message: 'Joined meeting successfully',
      data: meeting,
    });
  } catch (error) {
    console.error('[Meeting] Error joining meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to join meeting',
      error: error.message,
    });
  }
};

/**
 * Delete a meeting
 * DELETE /api/meetings/:id
 */
exports.deleteMeeting = async (req, res) => {
  try {
    const { id } = req.params;

    await prisma.meeting.delete({
      where: { id },
    });

    console.log(`[Meeting] Deleted meeting ${id}`);

    res.json({
      success: true,
      message: 'Meeting deleted successfully',
    });
  } catch (error) {
    console.error('[Meeting] Error deleting meeting:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete meeting',
      error: error.message,
    });
  }
};
