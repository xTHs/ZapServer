import { Entity, PrimaryColumn, Column, CreateDateColumn, ManyToOne, JoinColumn } from 'typeorm';
import { Usuario } from './Usuario';

@Entity({ schema: 'core', name: 'mensagem' })
export class Mensagem {
  @PrimaryColumn({ type: 'bigint' })
  id!: string;

  @PrimaryColumn({ name: 'service_id' })
  serviceId!: number;

  @Column({ name: 'remetente_id' })
  remetenteId!: number;

  @Column({ name: 'destinatario_id', nullable: true })
  destinatarioId?: number;

  @Column({ type: 'text' })
  texto!: string;

  @Column({ length: 20, default: 'user' })
  tipo!: 'user' | 'bot' | 'system';

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'remetente_id' })
  remetente!: Usuario;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'destinatario_id' })
  destinatario?: Usuario;
}