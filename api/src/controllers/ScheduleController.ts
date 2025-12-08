import { Response, NextFunction } from 'express';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';
import { ValidationError, NotFoundError, AuthorizationError, ConflictError } from '@/shared/errors';

export class ScheduleController {
  private servicoRepository = AppDataSource.getRepository(Servico);

  getAvailability = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { servico_id, data, janela } = req.body;

      if (!servico_id || !data) {
        throw new ValidationError('Service ID and date are required');
      }

      if (isNaN(parseInt(servico_id))) {
        throw new ValidationError('Invalid service ID');
      }

      const requestDate = new Date(data);
      if (isNaN(requestDate.getTime())) {
        throw new ValidationError('Invalid date format');
      }

      if (requestDate < new Date()) {
        throw new ValidationError('Date must be in the future');
      }

      if (janela && (!janela.inicio || !janela.fim)) {
        throw new ValidationError('Time window must have start and end times');
      }

      const service = await this.servicoRepository.findOne({
        where: { id: servico_id },
      });

      if (!service) {
        throw new NotFoundError('Service');
      }

      const slots = this.generateAvailabilitySlots(requestDate, janela);

      logger.info('Availability checked', { servico_id, data, slotsCount: slots.length });
      res.json(successResponse({ slots, date: data, service_id: servico_id }));
    } catch (error) {
      next(error);
    }
  };

  bookService = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { servico_id, prestador_id, horario_previsto } = req.body;
      const userId = req.user!.id;

      if (!servico_id || !horario_previsto) {
        throw new ValidationError('Service ID and scheduled time are required');
      }

      if (isNaN(parseInt(servico_id))) {
        throw new ValidationError('Invalid service ID');
      }

      if (prestador_id && isNaN(parseInt(prestador_id))) {
        throw new ValidationError('Invalid provider ID');
      }

      const scheduledTime = new Date(horario_previsto);
      if (isNaN(scheduledTime.getTime())) {
        throw new ValidationError('Invalid scheduled time format');
      }

      if (scheduledTime <= new Date()) {
        throw new ValidationError('Scheduled time must be in the future');
      }

      const service = await this.servicoRepository.findOne({
        where: { id: servico_id },
        relations: ['cliente'],
      });

      if (!service) {
        throw new NotFoundError('Service');
      }

      if (service.clienteId !== userId) {
        throw new AuthorizationError('Access denied');
      }

      if (service.status !== 'draft' && service.status !== 'open') {
        throw new ValidationError('Service is not available for booking');
      }

      const conflictingServices = await this.servicoRepository
        .createQueryBuilder('servico')
        .where('servico.prestadorId = :prestadorId', { prestadorId: prestador_id || service.prestadorId })
        .andWhere('servico.horarioPrevisto = :horarioPrevisto', { horarioPrevisto: scheduledTime })
        .andWhere('servico.status IN (:...statuses)', { statuses: ['assigned', 'in_progress'] })
        .andWhere('servico.id != :serviceId', { serviceId: servico_id })
        .getCount();

      if (conflictingServices > 0) {
        throw new ConflictError('Provider already has a service scheduled at this time');
      }

      const updateData: Partial<Servico> = {
        horarioPrevisto: scheduledTime,
        status: prestador_id ? 'assigned' : 'open',
      };

      if (prestador_id) {
        updateData.prestadorId = prestador_id;
      }

      await this.servicoRepository.update(servico_id, updateData);

      const updatedService = await this.servicoRepository.findOne({
        where: { id: servico_id },
        relations: ['cliente', 'prestador', 'categoria'],
      });

      logger.info('Service booked', { servico_id, prestador_id, horario_previsto, userId });
      res.json(successResponse({ service: updatedService }));
    } catch (error) {
      next(error);
    }
  };

  private generateAvailabilitySlots(date: Date, timeWindow?: { inicio: string; fim: string }): Array<{ inicio: string; fim: string }> {
    const slots: Array<{ inicio: string; fim: string }> = [];
    const dayOfWeek = date.getDay();

    if (dayOfWeek === 0 || dayOfWeek === 6) {
      return slots;
    }

    const defaultSlots = [
      { inicio: '08:00', fim: '09:00' },
      { inicio: '09:00', fim: '10:00' },
      { inicio: '10:00', fim: '11:00' },
      { inicio: '14:00', fim: '15:00' },
      { inicio: '15:00', fim: '16:00' },
      { inicio: '16:00', fim: '17:00' },
    ];

    if (timeWindow) {
      return defaultSlots.filter((slot) => {
        return slot.inicio >= timeWindow.inicio && slot.fim <= timeWindow.fim;
      });
    }

    return defaultSlots;
  }
}
