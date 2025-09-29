import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

@Entity({ schema: 'core', name: 'usuario' })
export class Usuario {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ type: 'varchar', length: 255 })
  nome!: string;

  @Column({ type: 'citext', unique: true })
  email!: string;

  @Column({ name: 'email_norm_sha', type: 'varchar', length: 64, unique: true })
  emailNormSha!: string;

  @Column({ name: 'telefone_encrypted', type: 'text', nullable: true })
  telefoneEncrypted?: string;

  @Column({ name: 'senha_hash', type: 'text' })
  senhaHash!: string;

  @Column({ type: 'varchar', length: 20 })
  tipo!: 'cliente' | 'prestador';

  @Column({ type: 'decimal', precision: 10, scale: 8, nullable: true })
  latitude?: number;

  @Column({ type: 'decimal', precision: 11, scale: 8, nullable: true })
  longitude?: number;

  @Column({ name: 'raio_km', type: 'int', default: 10 })
  raioKm!: number;

  @Column({ type: 'boolean', default: true })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
