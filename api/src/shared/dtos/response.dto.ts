export interface SuccessResponse<T = any> {
  data: T;
  message?: string;
}

export interface ErrorResponse {
  error: {
    code: string;
    message: string;
    details?: any;
  };
}

export interface PaginatedResponse<T = any> {
  data: T[];
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

export interface UserResponseDTO {
  id: number;
  nome: string;
  email: string;
  tipo: 'cliente' | 'prestador';
  ativo: boolean;
  createdAt: Date;
}

export interface ServiceResponseDTO {
  id: number;
  titulo: string;
  descricao?: string;
  categoriaId: number;
  clienteId: number;
  prestadorId?: number;
  status: string;
  precoEstimado?: number;
  enderecoTexto?: string;
  latitude?: number;
  longitude?: number;
  postedAt: Date;
}

export interface AuthResponseDTO {
  user: UserResponseDTO;
  accessToken: string;
  refreshToken: string;
}
