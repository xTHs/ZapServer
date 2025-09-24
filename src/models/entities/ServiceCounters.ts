import { Entity, PrimaryColumn, Column, UpdateDateColumn, OneToOne, JoinColumn } from 'typeorm';
import { Servico } from './Servico';

@Entity({ schema: 'core', name: 'service_counters' })
export class ServiceCounters {
  @PrimaryColumn({ name: 'service_id' })
  serviceId!: number;

  @Column({ name: 'msg_count', default: 0 })
  msgCount!: number;

  @Column({ name: 'media_count', default: 0 })
  mediaCount!: number;

  @Column({ name: 'rating_count', default: 0 })
  ratingCount!: number;

  @Column({ name: 'rating_sum', default: 0 })
  ratingSum!: number;

  @Column({ name: 'rating_avg', type: 'decimal', precision: 3, scale: 2, default: 0 })
  ratingAvg!: number;

  @Column({ name: 'last_msg_at', type: 'timestamptz', nullable: true })
  lastMsgAt?: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;

  @OneToOne(() => Servico, servico => servico.counters)
  @JoinColumn({ name: 'service_id' })
  servico!: Servico;
}