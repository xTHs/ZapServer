import swaggerJsdoc from 'swagger-jsdoc';

const options = {
  definition: {
    openapi: '3.1.0',
    info: {
      title: 'ZapServer API',
      version: '1.0.0',
      description: 'API completa para plataforma de serviços - Cliente e Prestador',
      contact: {
        name: 'ZapServer Team',
        email: 'dev@zapserver.com',
      },
    },
    servers: [
      {
        url:
          process.env.NODE_ENV === 'production'
            ? 'https://api.zapserver.com'
            : 'http://localhost:8847',
        description:
          process.env.NODE_ENV === 'production' ? 'Production server' : 'Development server',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
        },
      },
      schemas: {
        Error: {
          type: 'object',
          properties: {
            error: {
              type: 'object',
              properties: {
                code: { type: 'string' },
                message: { type: 'string' },
                details: { type: 'object' },
              },
            },
          },
        },
        User: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            nome: { type: 'string' },
            email: { type: 'string', format: 'email' },
            telefone: { type: 'string' },
            tipo: { type: 'string', enum: ['cliente', 'prestador'] },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Service: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            titulo: { type: 'string' },
            descricao: { type: 'string' },
            preco: { type: 'number' },
            categoria_id: { type: 'integer' },
            status: {
              type: 'string',
              enum: ['pendente', 'aceito', 'em_andamento', 'concluido', 'cancelado'],
            },
            cliente_id: { type: 'integer' },
            prestador_id: { type: 'integer' },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Payment: {
          type: 'object',
          properties: {
            id: { type: 'string' },
            service_id: { type: 'integer' },
            amount: { type: 'number' },
            payment_method: { type: 'string', enum: ['pix', 'credit_card', 'debit_card'] },
            status: { type: 'string', enum: ['pending', 'completed', 'failed', 'cancelled'] },
            provider: { type: 'string', enum: ['stripe', 'mercadopago'] },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
        Message: {
          type: 'object',
          properties: {
            id: { type: 'integer' },
            service_id: { type: 'integer' },
            sender_id: { type: 'integer' },
            content: { type: 'string' },
            created_at: { type: 'string', format: 'date-time' },
          },
        },
      },
      responses: {
        BadRequest: {
          description: 'Requisição inválida',
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/Error' },
            },
          },
        },
        Unauthorized: {
          description: 'Não autorizado',
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/Error' },
            },
          },
        },
        NotFound: {
          description: 'Recurso não encontrado',
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/Error' },
            },
          },
        },
      },
    },
    tags: [
      { name: 'Auth', description: 'Autenticação e autorização' },
      { name: 'Services', description: 'Gerenciamento de serviços' },
      { name: 'Payments', description: 'Processamento de pagamentos' },
      { name: 'Messages', description: 'Sistema de mensagens' },
      { name: 'Public', description: 'Endpoints públicos' },
      { name: 'Uploads', description: 'Upload de arquivos' },
      { name: 'Schedule', description: 'Agendamento de serviços' },
      { name: 'Payment Methods', description: 'Métodos de pagamento' },
    ],
    paths: {
      '/api/v1/auth/register': {
        post: {
          tags: ['Auth'],
          summary: 'Registrar novo usuário',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['nome', 'email', 'telefone', 'senha', 'tipo'],
                  properties: {
                    nome: { type: 'string', example: 'João Silva' },
                    email: { type: 'string', format: 'email', example: 'joao@email.com' },
                    telefone: { type: 'string', example: '11999999999' },
                    senha: { type: 'string', minLength: 6, example: 'senha123' },
                    tipo: { type: 'string', enum: ['cliente', 'prestador'], example: 'cliente' },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: 'Usuário criado com sucesso',
              content: {
                'application/json': {
                  schema: {
                    type: 'object',
                    properties: {
                      user: { $ref: '#/components/schemas/User' },
                      token: { type: 'string' },
                    },
                  },
                },
              },
            },
            400: { $ref: '#/components/responses/BadRequest' },
          },
        },
      },
      '/api/v1/auth/login': {
        post: {
          tags: ['Auth'],
          summary: 'Login do usuário',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['email', 'senha'],
                  properties: {
                    email: { type: 'string', format: 'email', example: 'joao@email.com' },
                    senha: { type: 'string', example: 'senha123' },
                  },
                },
              },
            },
          },
          responses: {
            200: {
              description: 'Login realizado com sucesso',
              content: {
                'application/json': {
                  schema: {
                    type: 'object',
                    properties: {
                      user: { $ref: '#/components/schemas/User' },
                      token: { type: 'string' },
                    },
                  },
                },
              },
            },
            401: { description: 'Credenciais inválidas' },
          },
        },
      },
      '/api/v1/auth/me': {
        get: {
          tags: ['Auth'],
          summary: 'Obter perfil do usuário logado',
          security: [{ bearerAuth: [] }],
          responses: {
            200: {
              description: 'Perfil do usuário',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/User' },
                },
              },
            },
            401: { description: 'Token inválido' },
          },
        },
      },
      '/api/v1/services/search': {
        get: {
          tags: ['Services'],
          summary: 'Buscar serviços',
          parameters: [
            { name: 'q', in: 'query', schema: { type: 'string' }, description: 'Termo de busca' },
            {
              name: 'categoria_id',
              in: 'query',
              schema: { type: 'integer' },
              description: 'ID da categoria',
            },
            { name: 'lat', in: 'query', schema: { type: 'number' }, description: 'Latitude' },
            { name: 'lon', in: 'query', schema: { type: 'number' }, description: 'Longitude' },
            {
              name: 'raio_km',
              in: 'query',
              schema: { type: 'number', default: 10 },
              description: 'Raio em km',
            },
            {
              name: 'page',
              in: 'query',
              schema: { type: 'integer', default: 1 },
              description: 'Página',
            },
            {
              name: 'pageSize',
              in: 'query',
              schema: { type: 'integer', default: 20 },
              description: 'Itens por página',
            },
          ],
          responses: {
            200: {
              description: 'Lista de serviços',
              content: {
                'application/json': {
                  schema: {
                    type: 'object',
                    properties: {
                      data: { type: 'array', items: { $ref: '#/components/schemas/Service' } },
                      pagination: {
                        type: 'object',
                        properties: {
                          page: { type: 'integer' },
                          pageSize: { type: 'integer' },
                          total: { type: 'integer' },
                          totalPages: { type: 'integer' },
                        },
                      },
                    },
                  },
                },
              },
            },
          },
        },
      },
      '/api/v1/payments': {
        post: {
          tags: ['Payments'],
          summary: 'Criar pagamento',
          security: [{ bearerAuth: [] }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['service_id', 'amount', 'payment_method'],
                  properties: {
                    service_id: { type: 'integer', example: 1 },
                    amount: { type: 'number', example: 150.0 },
                    payment_method: {
                      type: 'string',
                      enum: ['pix', 'credit_card', 'debit_card'],
                      example: 'pix',
                    },
                    provider: {
                      type: 'string',
                      enum: ['stripe', 'mercadopago'],
                      example: 'stripe',
                    },
                  },
                },
              },
            },
          },
          responses: {
            201: {
              description: 'Pagamento criado',
              content: {
                'application/json': {
                  schema: { $ref: '#/components/schemas/Payment' },
                },
              },
            },
          },
        },
      },
    },
  },
  apis: [],
};

export const completeSpecs = swaggerJsdoc(options);