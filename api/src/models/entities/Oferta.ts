import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { Usuario } from './Usuario';
import { Servico } from './Servico';

@Entity({ name: 'oferta' })
export class Oferta {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'servico_id', type: 'int' })
  servicoId!: number;

  @ManyToOne(() => Servico)
  @JoinColumn({ name: 'servico_id' })
  servico?: Servico;

  @Column({ name: 'prestador_id', type: 'int' })
  prestadorId!: number;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'prestador_id' })
  prestador?: Usuario;

  @Column({ name: 'preco_inicial', type: 'decimal', precision: 10, scale: 2 })
  precoInicial!: number;

  @Column({ name: 'preco_final', type: 'decimal', precision: 10, scale: 2, nullable: true })
  precoFinal?: number;

  @Column({ type: 'text', nullable: true })
  descricao?: string;

  @Column({ type: 'varchar', length: 20, default: 'pending' })
  status!: 'pending' | 'accepted' | 'rejected' | 'final_price_sent' | 'completed';

  @Column({ name: 'aceita_em', type: 'datetime', nullable: true })
  aceitaEm?: Date;

  @Column({ name: 'preco_final_enviado_em', type: 'datetime', nullable: true })
  precoFinalEnviadoEm?: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}