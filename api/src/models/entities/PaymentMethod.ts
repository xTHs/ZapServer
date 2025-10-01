import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

@Entity({ schema: 'billing', name: 'payment_methods' })
export class PaymentMethod {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ name: 'usuario_id', type: 'int' })
  usuarioId!: number;

  @Column({ type: 'varchar', length: 20 })
  tipo!: 'credit_card' | 'debit_card' | 'pix' | 'bank_transfer';

  @Column({ name: 'dados_encrypted', type: 'text' })
  dadosEncrypted!: string;

  @Column({ name: 'last_four_digits', type: 'varchar', length: 4, nullable: true })
  lastFourDigits?: string;

  @Column({ name: 'card_brand', type: 'varchar', length: 20, nullable: true })
  cardBrand?: string;

  @Column({ name: 'holder_name', type: 'varchar', length: 255, nullable: true })
  holderName?: string;

  @Column({ name: 'expiry_month', type: 'varchar', length: 2, nullable: true })
  expiryMonth?: string;

  @Column({ name: 'expiry_year', type: 'varchar', length: 4, nullable: true })
  expiryYear?: string;

  @Column({ type: 'boolean', default: true })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt!: Date;
}
