import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  Unique,
  BeforeInsert,
} from 'typeorm';

@Entity({ schema: 'core', name: 'mensagem_read' })
@Unique(['mensagemId', 'serviceId', 'usuarioId'])
export class MensagemRead {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'mensagem_id', type: 'bigint' })
  mensagemId!: string;

  @Column({ name: 'service_id', type: 'int' })
  serviceId!: number;

  @Column({ name: 'usuario_id', type: 'int' })
  usuarioId!: number;

  @CreateDateColumn({ name: 'read_at' })
  readAt!: Date;

  @BeforeInsert()
  validateRead() {
    if (!this.mensagemId || !this.serviceId || !this.usuarioId) {
      throw new Error('Message ID, service ID and user ID are required');
    }
  }
}
