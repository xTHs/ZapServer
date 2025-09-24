import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, UpdateDateColumn, ManyToOne, JoinColumn } from 'typeorm';
import { Usuario } from './Usuario';

@Entity({ schema: 'billing', name: 'payment_methods' })
export class PaymentMethod {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'usuario_id' })
  usuarioId!: number;

  @Column({ length: 20 })
  tipo!: 'credit_card' | 'debit_card' | 'pix' | 'bank_transfer';

  @Column({ name: 'dados_encrypted', type: 'text' })
  dadosEncrypted!: string;

  // Card-specific fields (only for cards)
  @Column({ name: 'last_four_digits', length: 4, nullable: true })
  lastFourDigits?: string;

  @Column({ name: 'card_brand', length: 20, nullable: true })
  cardBrand?: string;

  @Column({ name: 'holder_name', length: 255, nullable: true })
  holderName?: string;

  @Column({ name: 'expiry_month', length: 2, nullable: true })
  expiryMonth?: string;

  @Column({ name: 'expiry_year', length: 4, nullable: true })
  expiryYear?: string;

  @Column({ default: true })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;

  @ManyToOne(() => Usuario)
  @JoinColumn({ name: 'usuario_id' })
  usuario!: Usuario;
}