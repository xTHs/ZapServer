import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn, OneToMany } from 'typeorm';
import { Servico } from './Servico';

@Entity({ schema: 'core', name: 'usuario' })
export class Usuario {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ length: 255 })
  nome!: string;

  @Column({ type: 'citext', unique: true })
  email!: string;

  @Column({ name: 'email_norm_sha', length: 64, unique: true })
  emailNormSha!: string;

  @Column({ name: 'telefone_encrypted', type: 'text', nullable: true })
  telefoneEncrypted?: string;

  @Column({ name: 'senha_hash', type: 'text' })
  senhaHash!: string;

  @Column({ length: 20 })
  tipo!: 'cliente' | 'prestador';

  @Column({ type: 'decimal', precision: 10, scale: 8, nullable: true })
  latitude?: number;

  @Column({ type: 'decimal', precision: 11, scale: 8, nullable: true })
  longitude?: number;

  @Column({ name: 'raio_km', type: 'int', default: 10 })
  raioKm!: number;

  @Column({ default: true })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;

  @OneToMany(() => Servico, servico => servico.cliente)
  servicosCliente!: Servico[];

  @OneToMany(() => Servico, servico => servico.prestador)
  servicosPrestador!: Servico[];
}