import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
  BeforeInsert,
  BeforeUpdate,
} from 'typeorm';

@Entity({ schema: 'core', name: 'usuario' })
@Index(['tipo', 'ativo'])
@Index(['latitude', 'longitude'])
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

  @BeforeInsert()
  @BeforeUpdate()
  validateUser() {
    // Validate required fields
    if (!this.nome || this.nome.trim().length === 0) {
      throw new Error('Name is required');
    }
    
    if (!this.email || !this.email.includes('@')) {
      throw new Error('Valid email is required');
    }
    
    // Validate coordinates if provided
    if (this.latitude !== undefined && (this.latitude < -90 || this.latitude > 90)) {
      throw new Error('Invalid latitude');
    }
    
    if (this.longitude !== undefined && (this.longitude < -180 || this.longitude > 180)) {
      throw new Error('Invalid longitude');
    }
    
    // Validate radius
    if (this.raioKm && (this.raioKm < 1 || this.raioKm > 100)) {
      throw new Error('Radius must be between 1 and 100 km');
    }
    
    // Trim and sanitize name
    this.nome = this.nome.trim();
    this.email = this.email.toLowerCase().trim();
  }
}
