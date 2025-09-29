import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, Unique } from 'typeorm';

@Entity({ schema: 'core', name: 'avaliacao' })
@Unique(['serviceId', 'avaliadorId', 'avaliadoId'])
export class Avaliacao {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'service_id', type: 'int' })
  serviceId!: number;

  @Column({ name: 'avaliador_id', type: 'int' })
  avaliadorId!: number;

  @Column({ name: 'avaliado_id', type: 'int' })
  avaliadoId!: number;

  @Column({ type: 'int' })
  rating!: number;

  @Column({ type: 'text', nullable: true })
  comentario?: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;
}
