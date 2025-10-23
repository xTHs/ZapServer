import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn } from 'typeorm';

const isSqlite = (process.env.DB_CLIENT || '').toLowerCase() === 'sqlite';
const boolT = isSqlite ? { to: (v:boolean)=>v?1:0, from:(v:any)=>!!v } : undefined;

@Entity({ schema: isSqlite ? undefined : 'core', name: 'categoria' })

export class Categoria {
  @PrimaryGeneratedColumn()
  id!: number;

  @Column({ type: 'varchar', length: 100, unique: true })
  nome!: string;

  @Column({ type: 'text', nullable: true })
  descricao?: string;

  @Column({ type: 'varchar', length: 50, nullable: true })
  icone?: string;

@Column({ type: isSqlite ? 'integer' : 'boolean', default: true, transformer: boolT })
ativo!: boolean;

  @CreateDateColumn({ name: 'created_at' })
  createdAt!: Date;
}
