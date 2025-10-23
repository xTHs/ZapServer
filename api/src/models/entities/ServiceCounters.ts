import { Entity, PrimaryColumn, Column, UpdateDateColumn } from 'typeorm';

const isSqlite = (process.env.DB_CLIENT || '').toLowerCase() === 'sqlite';

@Entity({ schema: isSqlite ? undefined : 'core', name: 'service_counters' })

export class ServiceCounters {

@PrimaryColumn({ name: 'service_id', type: isSqlite ? 'text' : 'int' })
serviceId!: string;


  @Column({ name: 'msg_count', type: 'int', default: 0 })
  msgCount!: number;

  @Column({ name: 'media_count', type: 'int', default: 0 })
  mediaCount!: number;

  @Column({ name: 'rating_count', type: 'int', default: 0 })
  ratingCount!: number;

  @Column({ name: 'rating_sum', type: 'int', default: 0 })
  ratingSum!: number;

  @Column({ name: 'rating_avg', type: isSqlite ? 'real' : 'decimal', ...(isSqlite ? {} : { precision: 3, scale: 2 }), default: 0 })


@Column({ name: 'last_msg_at', type: isSqlite ? 'datetime' : ('timestamptz' as any), nullable: true })


  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
