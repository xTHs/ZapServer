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

@Entity({ name: 'servico' })
export class Servico {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'cliente_id', type: 'int' })
  clienteId!: number;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'cliente_id' })
  cliente?: Usuario;

  @Column({ name: 'prestador_id', type: 'int', nullable: true })
  prestadorId?: number;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'prestador_id' })
  prestador?: Usuario;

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
  status!: 'draft' | 'open' | 'with_offers' | 'in_progress' | 'awaiting_final_payment' | 'completed' | 'cancelled';

  @Column({ name: 'oferta_aceita_id', type: 'int', nullable: true })
  ofertaAceitaId?: number;

  @Column({ name: 'posted_at', type: 'datetime', default: () => 'CURRENT_TIMESTAMP' })
  postedAt!: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
