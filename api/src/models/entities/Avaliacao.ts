import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, Unique } from 'typeorm';

@Entity({ name: 'avaliacao' })
@Unique(['servicoId', 'avaliadorId', 'avaliadoId'])
export class Avaliacao {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'servico_id', type: 'int' })
  servicoId!: number;

  @Column({ name: 'avaliador_id', type: 'int' })
  avaliadorId!: number;

  @Column({ name: 'avaliado_id', type: 'int' })
  avaliadoId!: number;

  @Column({ type: 'int' })
  nota!: number;

  @Column({ type: 'text', nullable: true })
  comentario?: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;
}
