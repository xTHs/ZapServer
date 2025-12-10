import { Response } from 'express';
import { AppDataSource } from '../config/database';
import { Oferta } from '../models/entities/Oferta';
import { Servico } from '../models/entities/Servico';
import { AuthRequest } from '../middlewares/auth';

export class OfertaController {
  // Criar oferta
  static async create(req: AuthRequest, res: Response) {
    try {
      const { servicoId, precoInicial, descricao } = req.body;
      const prestadorId = req.user!.id;

      const servicoRepo = AppDataSource.getRepository(Servico);
      const servico = await servicoRepo.findOne({ where: { id: servicoId } });

      if (!servico || servico.status !== 'open') {
        return res.status(400).json({ error: { message: 'Serviço não disponível para ofertas' } });
      }

      const ofertaRepo = AppDataSource.getRepository(Oferta);
      const oferta = ofertaRepo.create({
        servicoId,
        prestadorId,
        precoInicial,
        descricao,
        status: 'pending', // garante estado inicial consistente
      });

      await ofertaRepo.save(oferta);

      // Atualizar status do serviço
      await servicoRepo.update(servicoId, { status: 'with_offers' });

      return res.json({ data: oferta, message: 'Oferta criada com sucesso' });
    } catch (error) {
      return res.status(500).json({ error: { message: 'Erro ao criar oferta' } });
    }
  }

  // Aceitar oferta
  static async accept(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const clienteId = req.user!.id;

      const ofertaRepo = AppDataSource.getRepository(Oferta);
      const oferta = await ofertaRepo.findOne({
        where: { id: parseInt(id) },
        relations: ['servico'],
      });

      if (!oferta || oferta.servico?.clienteId !== clienteId) {
        return res.status(404).json({ error: { message: 'Oferta não encontrada' } });
      }

      if (oferta.status !== 'pending') {
        return res.status(400).json({ error: { message: 'Oferta não pode ser aceita' } });
      }

      // Aceitar oferta
      await ofertaRepo.update(id, {
        status: 'accepted',
        aceitaEm: new Date(),
      });

      // Atualizar serviço
      const servicoRepo = AppDataSource.getRepository(Servico);
      await servicoRepo.update(oferta.servicoId, {
        status: 'in_progress',
        prestadorId: oferta.prestadorId,
        ofertaAceitaId: oferta.id,
      });

      return res.json({ message: 'Oferta aceita com sucesso' });
    } catch (error) {
      return res.status(500).json({ error: { message: 'Erro ao aceitar oferta' } });
    }
  }

  // Enviar preço final
  static async sendFinalPrice(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const { precoFinal } = req.body;
      const prestadorId = req.user!.id;

      const ofertaRepo = AppDataSource.getRepository(Oferta);
      const oferta = await ofertaRepo.findOne({
        where: { id: parseInt(id), prestadorId },
      });

      if (!oferta || oferta.status !== 'accepted') {
        return res.status(404).json({ error: { message: 'Oferta não encontrada ou não aceita' } });
      }

      await ofertaRepo.update(id, {
        precoFinal,
        status: 'final_price_sent',
        precoFinalEnviadoEm: new Date(),
      });

      // Atualizar serviço
      const servicoRepo = AppDataSource.getRepository(Servico);
      await servicoRepo.update(oferta.servicoId, {
        status: 'awaiting_final_payment',
      });

      return res.json({ message: 'Preço final enviado com sucesso' });
    } catch (error) {
      return res.status(500).json({ error: { message: 'Erro ao enviar preço final' } });
    }
  }

  // Aceitar preço final e concluir
  static async acceptFinalPrice(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const clienteId = req.user!.id;

      const ofertaRepo = AppDataSource.getRepository(Oferta);
      const oferta = await ofertaRepo.findOne({
        where: { id: parseInt(id) },
        relations: ['servico'],
      });

      if (!oferta || oferta.servico?.clienteId !== clienteId) {
        return res.status(404).json({ error: { message: 'Oferta não encontrada' } });
      }

      if (oferta.status !== 'final_price_sent') {
        return res.status(400).json({ error: { message: 'Preço final não foi enviado' } });
      }

      await ofertaRepo.update(id, { status: 'completed' });

      // Concluir serviço
      const servicoRepo = AppDataSource.getRepository(Servico);
      await servicoRepo.update(oferta.servicoId, { status: 'completed' });

      return res.json({ message: 'Serviço concluído com sucesso' });
    } catch (error) {
      return res.status(500).json({ error: { message: 'Erro ao concluir serviço' } });
    }
  }

  // Listar ofertas de um serviço
  static async getByService(req: AuthRequest, res: Response) {
    try {
      const { servicoId } = req.params;

      const ofertaRepo = AppDataSource.getRepository(Oferta);
      const ofertas = await ofertaRepo.find({
        where: { servicoId: parseInt(servicoId) },
        relations: ['prestador'],
        order: { createdAt: 'DESC' },
      });

      return res.json({ data: ofertas });
    } catch (error) {
      return res.status(500).json({ error: { message: 'Erro ao buscar ofertas' } });
    }
  }
}
