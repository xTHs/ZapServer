import { Entity, PrimaryColumn, Column, CreateDateColumn } from 'typeorm';

@Entity({ schema: 'core', name: 'midia' })
export class Midia {
  @PrimaryColumn({ type: 'bigint' })
  id!: string;

  @PrimaryColumn({ name: 'service_id', type: 'int' })
  serviceId!: number;

  @Column({ name: 'usuario_id', type: 'int' })
  usuarioId!: number;

  @Column({ name: 'object_key', type: 'varchar', length: 500 })
  objectKey!: string;

  @Column({ name: 'mime_type', type: 'varchar', length: 100 })
  mimeType!: string;

  @Column({ name: 'file_size', type: 'bigint', nullable: true })
  fileSize?: number;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;
}
