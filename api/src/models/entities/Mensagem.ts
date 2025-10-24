import {
  Entity,
  PrimaryColumn,
  Column,
  CreateDateColumn,
  BeforeInsert,
  BeforeUpdate,
} from 'typeorm';

@Entity({ schema: 'core', name: 'mensagem' })
export class Mensagem {
  @PrimaryColumn({ type: 'bigint' })
  id!: string;

  @PrimaryColumn({ name: 'service_id', type: 'int' })
  serviceId!: number;

  @Column({ name: 'remetente_id', type: 'int' })
  remetenteId!: number;

  @Column({ name: 'destinatario_id', type: 'int', nullable: true })
  destinatarioId?: number;

  @Column({ type: 'text' })
  texto!: string;

  @Column({ type: 'varchar', length: 20, default: 'user' })
  tipo!: 'user' | 'bot' | 'system';

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @BeforeInsert()
  @BeforeUpdate()
  validateMessage() {
    if (!this.texto || this.texto.trim().length === 0) {
      throw new Error('Message text cannot be empty');
    }

    if (this.texto.length > 1000) {
      throw new Error('Message text too long');
    }

    // Sanitize message text
    this.texto = this.texto.trim().substring(0, 1000);
  }
}
