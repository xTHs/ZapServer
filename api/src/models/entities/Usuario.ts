import {
  Entity,
  PrimaryColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
} from 'typeorm';

const isSqlite = (process.env.DB_CLIENT || '').toLowerCase() === 'sqlite';

// Converte 0/1 <-> boolean no SQLite
const boolTransformer =
  isSqlite
    ? { to: (v: boolean) => (v ? 1 : 0), from: (v: any) => !!v }
    : undefined;

@Entity({
  schema: isSqlite ? undefined : 'core',
  name: 'users',                          // usa a TABELA EXISTENTE
})
export class Usuario {
  // Em 'users' (schema atual), o id é TEXT (uuid). Então usamos PrimaryColumn('text')
  @PrimaryColumn('text')
  id!: string;                            // gere uuid no service ao criar usuário

  // name -> nome
  @Column({ name: 'name', type: isSqlite ? 'text' : 'varchar', length: isSqlite ? undefined : 255 })
  nome!: string;

  // email -> email (unique em PG; no SQLite garantimos com índice COLLATE NOCASE já criado)
  @Index(isSqlite ? { unique: true } : undefined)
  @Column({
    name: 'email',
    type: isSqlite ? 'text' : ('citext' as any),
    unique: !isSqlite,
    collation: isSqlite ? 'NOCASE' : undefined,
  })
  email!: string;

  // Campo não existe na sua tabela 'users' em inglês.
  // Se você precisar dele, deixe nullable e depois fazemos um ALTER TABLE.
  @Column({ name: 'email_norm_sha', type: isSqlite ? 'text' : 'varchar', length: isSqlite ? undefined : 64, nullable: true, unique: false })
  emailNormSha?: string | null;

  // phone_encrypted -> telefoneEncrypted
  @Column({ name: 'phone_encrypted', type: 'text', nullable: true })
  telefoneEncrypted?: string | null;

  // password_hash -> senhaHash
  @Column({ name: 'password_hash', type: 'text' })
  senhaHash!: string;

  // role -> tipo ('client' | 'provider' | 'admin')
  @Column({ name: 'role', type: isSqlite ? 'text' : 'varchar', length: isSqlite ? undefined : 20 })
  tipo!: 'cliente' | 'prestador' | 'admin';

  // Estes não existem na sua 'users' em inglês. Deixe como opcionais e nullable.
  @Column({ name: 'latitude', type: isSqlite ? 'real' : 'decimal', nullable: true })
  latitude?: number | null;

  @Column({ name: 'longitude', type: isSqlite ? 'real' : 'decimal', nullable: true })
  longitude?: number | null;

  @Column({ name: 'raio_km', type: isSqlite ? 'integer' : 'int', nullable: true })
  raioKm?: number | null;

  // is_active -> ativo
  @Column({
    name: 'is_active',
    type: isSqlite ? 'integer' : 'boolean',
    default: true,
    transformer: boolTransformer,
  })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at', type: isSqlite ? 'datetime' : 'timestamp with time zone' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at', type: isSqlite ? 'datetime' : 'timestamp with time zone' })
  updatedAt!: Date;
}
