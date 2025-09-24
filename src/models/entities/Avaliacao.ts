import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, ManyToOne, JoinColumn, Unique } from 'typeorm';
import { Usuario } from './Usuario';
import { Servico } from './Servico';

@Entity({ schema: 'core', name: 'avaliacao' })
@Unique(['serviceId', 'avaliadorId', 'avaliadoId'])
export class Avaliacao {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'service_id' })
  serviceId!: number;

  @Column({ name: 'avaliador_id' })
  avaliadorId!: number;

  @Column({ name: 'avaliado_id' })
  avaliadoId!: number;

  @Column({ type: 'int' })
  rating!: number;

  @Column({ type: 'text', nullable: true })
  comentario?: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @ManyToOne(() => Servico)
  @JoinColumn({ name: 'service_id' })
  servico!: Servico;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'avaliador_id' })
  avaliador!: Usuario;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'avaliado_id' })
  avaliado!: Usuario;
}