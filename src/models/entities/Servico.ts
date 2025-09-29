import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

@Entity({ schema: 'core', name: 'servico' })
export class Servico {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'cliente_id', type: 'int' })
  clienteId!: number;

  @Column({ name: 'prestador_id', type: 'int', nullable: true })
  prestadorId?: number;

  @Column({ name: 'categoria_id', type: 'int' })
  categoriaId!: number;

  @Column({ type: 'varchar', length: 255 })
  titulo!: string;

  @Column({ type: 'text', nullable: true })
  descricao?: string;

  @Column({ name: 'preco_estimado', type: 'decimal', precision: 10, scale: 2, nullable: true })
  precoEstimado?: number;

  @Column({ name: 'endereco_texto', type: 'text', nullable: true })
  enderecoTexto?: string;

  @Column({ type: 'decimal', precision: 10, scale: 8, nullable: true })
  latitude?: number;

  @Column({ type: 'decimal', precision: 11, scale: 8, nullable: true })
  longitude?: number;

  @Column({ name: 'horario_previsto', type: 'timestamptz', nullable: true })
  horarioPrevisto?: Date;

  @Column({ type: 'varchar', length: 20, default: 'draft' })
  status!: 'draft' | 'open' | 'assigned' | 'in_progress' | 'completed' | 'cancelled';

  @Column({ name: 'posted_at', type: 'timestamptz', default: () => 'NOW()' })
  postedAt!: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
