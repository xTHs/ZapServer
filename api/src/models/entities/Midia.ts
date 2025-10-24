import { Entity, PrimaryColumn, Column, CreateDateColumn, Index, BeforeInsert } from 'typeorm';

@Entity({ schema: 'core', name: 'midia' })
@Index(['serviceId', 'createdAt'])
@Index(['usuarioId'])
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

  @BeforeInsert()
  validateMedia() {
    if (!this.objectKey || !this.mimeType) {
      throw new Error('Object key and MIME type are required');
    }
    
    if (this.fileSize && this.fileSize > 10 * 1024 * 1024) {
      throw new Error('File size too large');
    }
  }
}
