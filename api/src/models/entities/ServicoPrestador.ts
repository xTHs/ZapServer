import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  Index,
} from 'typeorm';

@Entity({ name: 'servico_prestador' })
@Index(['servicoId', 'prestadorId'], { unique: true })
export class ServicoPrestador {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'servico_id', type: 'int', nullable: false })
  servicoId!: number;

  @Column({ name: 'prestador_id', type: 'int', nullable: false })
  prestadorId!: number;

  @Column({
    type: 'varchar',
    length: 20,
    default: 'pending',
  })
  status!: 'pending' | 'accepted' | 'rejected' | 'cancelled';

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;
}
