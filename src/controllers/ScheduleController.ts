import { Request, Response } from 'express';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { AuthRequest } from '@/middlewares/auth';

export class ScheduleController {
  private servicoRepository = AppDataSource.getRepository(Servico);

  getAvailability = async (req: Request, res: Response) => {
    try {
      const { servico_id, data, janela } = req.body;

      // Simulated availability slots
      const slots = [
        { inicio: '08:00', fim: '09:00' },
        { inicio: '10:00', fim: '11:00' },
        { inicio: '14:00', fim: '15:00' },
        { inicio: '16:00', fim: '17:00' },
      ];

      res.json({ slots });
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  bookService = async (req: AuthRequest, res: Response) => {
    try {
      const { servico_id, prestador_id, horario_previsto } = req.body;

      const service = await this.servicoRepository.findOne({
        where: { id: servico_id },
      });

      if (!service) {
        return res.status(404).json({
          error: {
            code: 'RESOURCE_NOT_FOUND',
            message: 'Serviço não encontrado',
          },
        });
      }

      // Update service with booking
      await this.servicoRepository.update(servico_id, {
        prestadorId: prestador_id,
        horarioPrevisto: new Date(horario_previsto),
        status: 'assigned',
      });

      const updatedService = await this.servicoRepository.findOne({
        where: { id: servico_id },
        relations: ['cliente', 'prestador', 'categoria'],
      });

      res.json(updatedService);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };
}
