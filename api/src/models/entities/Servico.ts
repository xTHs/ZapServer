import {
  Entity,
  PrimaryColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

const isSqlite = (process.env.DB_CLIENT || '').toLowerCase() === 'sqlite';

@Entity({
  schema: isSqlite ? undefined : 'core',
  name: 'services', // tabela existente no seu SQLite
})
export class Servico {
  // Em SQLite/PG atual, services.id é TEXT/uuid
  @PrimaryColumn('text')
  id!: string;

  @Column({ name: 'client_id', type: isSqlite ? 'text' : 'varchar' })
  clienteId!: string; // referencia users.id (uuid)

  @Column({ name: 'provider_id', type: isSqlite ? 'text' : 'varchar', nullable: true })
  prestadorId?: string | null;

  @Column({ name: 'category_id', type: isSqlite ? 'text' : 'varchar' })
  categoriaId!: string;

  @Column({ name: 'title', type: isSqlite ? 'text' : 'varchar', length: isSqlite ? undefined : 255 })
  titulo!: string;

  @Column({ name: 'description', type: 'text', nullable: true })
  descricao?: string | null;

  // No schema atual, valor é em centavos (INTEGER)
  @Column({ name: 'price_cents', type: isSqlite ? 'integer' : 'int', default: 0 })
  precoCentavos!: number;

  @Column({ name: 'currency', type: isSqlite ? 'text' : 'varchar', default: 'BRL' })
  moeda!: string;

  // 'timestamptz' não existe no SQLite → use 'datetime' quando sqlite
  @Column({
    name: 'scheduled_at',
    type: isSqlite ? 'datetime' : ('timestamptz' as any),
    nullable: true,
  })
  horarioPrevisto?: Date | null;

  // Status conforme tabela (usa 'canceled' com one L)
  @Column({
    name: 'status',
    type: isSqlite ? 'text' : 'varchar',
    default: 'draft',
  })
  status!:
    | 'draft'
    | 'open'
    | 'assigned'
    | 'in_progress'
    | 'completed'
    | 'canceled';

  @CreateDateColumn({
    name: 'created_at',
    type: isSqlite ? 'datetime' : ('timestamptz' as any),
  })
  createdAt!: Date;

  @UpdateDateColumn({
    name: 'updated_at',
    type: isSqlite ? 'datetime' : ('timestamptz' as any),
  })
  updatedAt!: Date;
}
