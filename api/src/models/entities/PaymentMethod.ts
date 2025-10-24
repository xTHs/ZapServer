import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  Index,
  BeforeInsert,
  BeforeUpdate,
} from 'typeorm';

@Entity({ schema: 'billing', name: 'payment_methods' })
@Index(['usuarioId', 'ativo'])
@Index(['tipo', 'ativo'])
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

  @BeforeInsert()
  @BeforeUpdate()
  validatePaymentMethod() {
    // Validate required fields
    if (!this.usuarioId || !this.tipo || !this.dadosEncrypted) {
      throw new Error('User ID, type and encrypted data are required');
    }

    // Validate card-specific fields
    if (this.tipo === 'credit_card' || this.tipo === 'debit_card') {
      if (!this.lastFourDigits || !this.cardBrand || !this.holderName) {
        throw new Error('Card details are required for card payment methods');
      }
      
      if (!this.expiryMonth || !this.expiryYear) {
        throw new Error('Card expiry date is required');
      }
      
      // Validate expiry format
      const month = parseInt(this.expiryMonth);
      const year = parseInt(this.expiryYear);
      
      if (month < 1 || month > 12) {
        throw new Error('Invalid expiry month');
      }
      
      if (year < new Date().getFullYear()) {
        throw new Error('Card has expired');
      }
    }

    // Sanitize holder name
    if (this.holderName) {
      this.holderName = this.holderName.trim().toUpperCase();
    }
  }

  // Helper method to check if card is expired
  isExpired(): boolean {
    if (!this.expiryMonth || !this.expiryYear) return false;
    
    const now = new Date();
    const expiry = new Date(parseInt(this.expiryYear), parseInt(this.expiryMonth) - 1);
    return expiry < now;
  }
}
