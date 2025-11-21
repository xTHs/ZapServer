import { Request, Response } from 'express';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';

class ScheduleError extends Error {
  constructor(
    message: string,
    public _code: string,
    public _statusCode: number = 400
  ) {
    super(message);
    this.name = 'ScheduleError';
  }
}

export class ScheduleController {
  private servicoRepository = AppDataSource.getRepository(Servico);

  getAvailability = async (req: Request, res: Response) => {
    try {
      const { servico_id, data, janela } = req.body;

      // Validate required fields
      if (!servico_id || !data) {
        throw new ScheduleError('Service ID and date are required', 'MISSING_REQUIRED_FIELDS');
      }

      // Validate service ID
      if (isNaN(parseInt(servico_id))) {
        throw new ScheduleError('Invalid service ID', 'INVALID_SERVICE_ID');
      }

      // Validate date format
      const requestDate = new Date(data);
      if (isNaN(requestDate.getTime())) {
        throw new ScheduleError('Invalid date format', 'INVALID_DATE');
      }

      // Check if date is in the future
      const now = new Date();
      if (requestDate < now) {
        throw new ScheduleError('Date must be in the future', 'PAST_DATE');
      }

      // Validate time window if provided
      if (janela && (!janela.inicio || !janela.fim)) {
        throw new ScheduleError('Time window must have start and end times', 'INVALID_TIME_WINDOW');
      }

      // Check if service exists
      const service = await this.servicoRepository.findOne({
        where: { id: servico_id },
      });

      if (!service) {
        throw new ScheduleError('Service not found', 'SERVICE_NOT_FOUND', 404);
      }

      // Generate availability slots based on date and time window
      const slots = this.generateAvailabilitySlots(requestDate, janela);

      logger.info('Availability checked', { servico_id, data, slotsCount: slots.length });
      res.json({ slots, date: data, service_id: servico_id });
    } catch (error: any) {
      logger.error('Availability check failed', { error: error.message, body: req.body });
      const statusCode = error instanceof ScheduleError ? error._statusCode : 500;
      res.status(statusCode).json({
        error: {
          code: error instanceof ScheduleError ? error._code : 'AVAILABILITY_ERROR',
          message: error instanceof ScheduleError ? error.message : 'Failed to check availability',
        },
      });
    }
  };

  bookService = async (req: AuthRequest, res: Response) => {
    try {
      const { servico_id, prestador_id, horario_previsto } = req.body;
      const userId = req.user!.id;

      // Validate required fields
      if (!servico_id || !horario_previsto) {
        throw new ScheduleError(
          'Service ID and scheduled time are required',
          'MISSING_REQUIRED_FIELDS'
        );
      }

      // Validate IDs
      if (isNaN(parseInt(servico_id))) {
        throw new ScheduleError('Invalid service ID', 'INVALID_SERVICE_ID');
      }

      if (prestador_id && isNaN(parseInt(prestador_id))) {
        throw new ScheduleError('Invalid provider ID', 'INVALID_PROVIDER_ID');
      }

      // Validate scheduled time
      const scheduledTime = new Date(horario_previsto);
      if (isNaN(scheduledTime.getTime())) {
        throw new ScheduleError('Invalid scheduled time format', 'INVALID_TIME_FORMAT');
      }

      // Check if time is in the future
      const now = new Date();
      if (scheduledTime <= now) {
        throw new ScheduleError('Scheduled time must be in the future', 'PAST_TIME');
      }

      // Find and validate service
      const service = await this.servicoRepository.findOne({
        where: { id: servico_id },
        relations: ['cliente'],
      });

      if (!service) {
        throw new ScheduleError('Service not found', 'SERVICE_NOT_FOUND', 404);
      }

      // Check if user owns the service or is authorized
      if (service.clienteId !== userId) {
        throw new ScheduleError('Access denied', 'ACCESS_DENIED', 403);
      }

      // Check if service is in a bookable state
      if (service.status !== 'draft' && service.status !== 'open') {
        throw new ScheduleError('Service is not available for booking', 'SERVICE_NOT_BOOKABLE');
      }

      // Check for scheduling conflicts
      const conflictingServices = await this.servicoRepository
        .createQueryBuilder('servico')
        .where('servico.prestadorId = :prestadorId', { prestadorId: prestador_id || service.prestadorId })
        .andWhere('servico.horarioPrevisto = :horarioPrevisto', { horarioPrevisto: scheduledTime })
        .andWhere('servico.status IN (:...statuses)', { statuses: ['assigned', 'in_progress'] })
        .andWhere('servico.id != :serviceId', { serviceId: servico_id })
        .getCount();

      if (conflictingServices > 0) {
        throw new ScheduleError(
          'Provider already has a service scheduled at this time',
          'SCHEDULE_CONFLICT',
          409
        );
      }

      // Update service with booking information
      const updateData: Partial<Servico> = {
        horarioPrevisto: scheduledTime,
        status: prestador_id ? 'assigned' : 'open',
      };

      if (prestador_id) {
        updateData.prestadorId = prestador_id;
      }

      await this.servicoRepository.update(servico_id, updateData);

      // Fetch updated service with relations
      const updatedService = await this.servicoRepository.findOne({
        where: { id: servico_id },
        relations: ['cliente', 'prestador', 'categoria'],
      });

      logger.info('Service booked successfully', {
        servico_id,
        prestador_id,
        horario_previsto,
        userId,
      });

      res.json({
        message: 'Service booked successfully',
        service: updatedService,
      });
    } catch (error: any) {
      logger.error('Service booking failed', {
        error: error.message,
        body: req.body,
        userId: req.user?.id,
      });

      const statusCode = error instanceof ScheduleError ? error._statusCode : 500;
      res.status(statusCode).json({
        error: {
          code: error instanceof ScheduleError ? error._code : 'BOOKING_ERROR',
          message: error instanceof ScheduleError ? error.message : 'Failed to book service',
        },
      });
    }
  };

  private generateAvailabilitySlots(date: Date, timeWindow?: { inicio: string; fim: string }) {
    const slots = [];
    const dayOfWeek = date.getDay();

    // Skip weekends for this example
    if (dayOfWeek === 0 || dayOfWeek === 6) {
      return slots;
    }

    // Default business hours
    const defaultSlots = [
      { inicio: '08:00', fim: '09:00' },
      { inicio: '09:00', fim: '10:00' },
      { inicio: '10:00', fim: '11:00' },
      { inicio: '14:00', fim: '15:00' },
      { inicio: '15:00', fim: '16:00' },
      { inicio: '16:00', fim: '17:00' },
    ];

    // Filter slots based on time window if provided
    if (timeWindow) {
      return defaultSlots.filter((slot) => {
        return slot.inicio >= timeWindow.inicio && slot.fim <= timeWindow.fim;
      });
    }

    return defaultSlots;
  }
}
