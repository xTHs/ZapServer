import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, ManyToOne, JoinColumn, Unique } from 'typeorm';
import { Usuario } from './Usuario';

@Entity({ schema: 'core', name: 'mensagem_read' })
@Unique(['mensagemId', 'serviceId', 'usuarioId'])
export class MensagemRead {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'mensagem_id', type: 'bigint' })
  mensagemId!: string;

  @Column({ name: 'service_id' })
  serviceId!: number;

  @Column({ name: 'usuario_id' })
  usuarioId!: number;

  @CreateDateColumn({ name: 'read_at' })
  readAt!: Date;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'usuario_id' })
  usuario!: Usuario;
}