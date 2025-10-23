import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
} from 'typeorm';

const isSqlite = (process.env.DB_CLIENT || '').toLowerCase() === 'sqlite';

/** Transform numérico para SQLite (grava como REAL, lê como number) */
const numberTransformer = {
  to: (v?: number | null) => (v ?? null),
  from: (v: any) => (v === null || v === undefined ? null : Number(v)),
};

@Entity({
  // Em Postgres usamos schema 'core'; no SQLite o driver ignora schema
  schema: isSqlite ? undefined : 'core',
  name: 'usuario',
})
export class Usuario {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ type: isSqlite ? 'text' : 'varchar', length: isSqlite ? undefined : 255 })
  nome!: string;

  // 'citext' -> 'text' + collation NOCASE no SQLite (case-insensitive)
  @Index(isSqlite ? { unique: true } : undefined)
  @Column({
    type: isSqlite ? 'text' : ('citext' as any),
    unique: !isSqlite,                   // em PG mantemos unique na coluna
    collation: isSqlite ? 'NOCASE' : undefined,
  })
  email!: string;

  @Column({ name: 'email_norm_sha', type: 'varchar', length: 64, unique: true })
  emailNormSha!: string;

  @Column({ name: 'telefone_encrypted', type: 'text', nullable: true })
  telefoneEncrypted?: string;

  @Column({ name: 'senha_hash', type: 'text' })
  senhaHash!: string;

  @Column({ type: 'varchar', length: 20 })
  tipo!: 'cliente' | 'prestador';

  // SQLite não tem DECIMAL exato; usamos REAL + transformer
  @Column({
    type: isSqlite ? 'real' : 'decimal',
    precision: isSqlite ? undefined : 10,
    scale: isSqlite ? undefined : 8,
    nullable: true,
    transformer: isSqlite ? numberTransformer : undefined,
  })
  latitude?: number | null;

  @Column({
    type: isSqlite ? 'real' : 'decimal',
    precision: isSqlite ? undefined : 11,
    scale: isSqlite ? undefined : 8,
    nullable: true,
    transformer: isSqlite ? numberTransformer : undefined,
  })
  longitude?: number | null;

  @Column({ name: 'raio_km', type: isSqlite ? 'integer' : 'int', default: 10 })
  raioKm!: number;

  @Column({ type: isSqlite ? 'integer' : 'boolean', default: true, transformer: isSqlite ? {
    to: (v: boolean) => (v ? 1 : 0),
    from: (v: any) => !!v,
  } : undefined })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at', type: isSqlite ? 'datetime' : 'timestamp with time zone' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at', type: isSqlite ? 'datetime' : 'timestamp with time zone' })
  updatedAt!: Date;
}
