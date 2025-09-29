import { Entity, PrimaryColumn, Column, UpdateDateColumn } from 'typeorm';

@Entity({ schema: 'core', name: 'service_counters' })
export class ServiceCounters {
  @PrimaryColumn({ name: 'service_id', type: 'int' })
  serviceId!: number;

  @Column({ name: 'msg_count', type: 'int', default: 0 })
  msgCount!: number;

  @Column({ name: 'media_count', type: 'int', default: 0 })
  mediaCount!: number;

  @Column({ name: 'rating_count', type: 'int', default: 0 })
  ratingCount!: number;

  @Column({ name: 'rating_sum', type: 'int', default: 0 })
  ratingSum!: number;

  @Column({ name: 'rating_avg', type: 'decimal', precision: 3, scale: 2, default: 0 })
  ratingAvg!: number;

  @Column({ name: 'last_msg_at', type: 'timestamptz', nullable: true })
  lastMsgAt?: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
