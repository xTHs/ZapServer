import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

@Entity({ name: 'servico' })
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

  @Column({ name: 'horario_previsto', type: 'datetime', nullable: true })
  horarioPrevisto?: Date;

  @Column({ type: 'varchar', length: 20, default: 'open' })
  status!: 'draft' | 'open' | 'assigned' | 'in_progress' | 'completed' | 'cancelled';

  @Column({ name: 'cliente_concluiu', type: 'boolean', default: false })
  clienteConcluiu!: boolean;

  @Column({ name: 'prestador_concluiu', type: 'boolean', default: false })
  prestadorConcluiu!: boolean;

  @Column({ name: 'cancelado_por', type: 'varchar', length: 20, nullable: true })
  canceladoPor?: 'cliente' | 'prestador';

  @Column({ name: 'motivo_cancelamento', type: 'text', nullable: true })
  motivoCancelamento?: string;

  @Column({ name: 'cliente_concluiu_em', type: 'datetime', nullable: true })
  clienteConcluiuEm?: Date;

  @Column({ name: 'prestador_concluiu_em', type: 'datetime', nullable: true })
  prestadorConcluiuEm?: Date;

  @Column({ name: 'cancelado_em', type: 'datetime', nullable: true })
  canceladoEm?: Date;

  @Column({ name: 'posted_at', type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  postedAt!: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
