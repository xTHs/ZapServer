import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn, ManyToOne, JoinColumn, OneToOne } from 'typeorm';
import { Usuario } from './Usuario';
import { Categoria } from './Categoria';
import { ServiceCounters } from './ServiceCounters';

@Entity({ schema: 'core', name: 'servico' })
export class Servico {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'cliente_id' })
  clienteId!: number;

  @Column({ name: 'prestador_id', nullable: true })
  prestadorId?: number;

  @Column({ name: 'categoria_id' })
  categoriaId!: number;

  @Column({ length: 255 })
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

  @Column({ length: 20, default: 'draft' })
  status!: 'draft' | 'open' | 'assigned' | 'in_progress' | 'completed' | 'cancelled';

  @Column({ name: 'posted_at', type: 'timestamptz', default: () => 'NOW()' })
  postedAt!: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;

  @ManyToOne(() => Usuario, usuario => usuario.servicosCliente)
  @JoinColumn({ name: 'cliente_id' })
  cliente!: Usuario;

  @ManyToOne(() => Usuario, usuario => usuario.servicosPrestador)
  @JoinColumn({ name: 'prestador_id' })
  prestador?: Usuario;

  @ManyToOne(() => Categoria, categoria => categoria.servicos)
  @JoinColumn({ name: 'categoria_id' })
  categoria!: Categoria;

  @OneToOne(() => ServiceCounters, counters => counters.servico)
  counters?: ServiceCounters;
}