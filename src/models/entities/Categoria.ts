import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, OneToMany } from 'typeorm';
import { Servico } from './Servico';

@Entity({ schema: 'core', name: 'categoria' })
export class Categoria {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ length: 100, unique: true })
  nome!: string;

  @Column({ type: 'text', nullable: true })
  descricao?: string;

  @Column({ length: 50, nullable: true })
  icone?: string;

  @Column({ default: true })
  ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;

  @OneToMany(() => Servico, servico => servico.categoria)
  servicos!: Servico[];
}