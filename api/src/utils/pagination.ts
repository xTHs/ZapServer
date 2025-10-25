export interface PaginationResult<T> {
  data: T[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
  hasNext: boolean;
  hasPrev: boolean;
}

class PaginationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'PaginationError';
  }
}

export const createPaginationResult = <T>(
  data: T[],
  total: number,
  page: number,
  pageSize: number
): PaginationResult<T> => {
  try {
    // Validate inputs
    if (!Array.isArray(data)) {
      throw new PaginationError('Data must be an array');
    }

    if (typeof total !== 'number' || total < 0 || !Number.isInteger(total)) {
      throw new PaginationError('Total must be a non-negative integer');
    }

    if (typeof page !== 'number' || page < 1 || !Number.isInteger(page)) {
      throw new PaginationError('Page must be a positive integer');
    }

    if (
      typeof pageSize !== 'number' ||
      pageSize < 1 ||
      pageSize > 1000 ||
      !Number.isInteger(pageSize)
    ) {
      throw new PaginationError('Page size must be between 1 and 1000');
    }

    const totalPages = Math.max(1, Math.ceil(total / pageSize));

    return {
      data,
      total,
      page,
      pageSize,
      totalPages,
      hasNext: page < totalPages,
      hasPrev: page > 1,
    };
  } catch (error) {
    throw error instanceof PaginationError
      ? error
      : new PaginationError('Invalid pagination parameters');
  }
};

export const validatePaginationParams = (page?: number, pageSize?: number) => {
  const validatedPage = Math.max(1, Math.min(page || 1, 10000));
  const validatedPageSize = Math.max(1, Math.min(pageSize || 20, 100));

  return { page: validatedPage, pageSize: validatedPageSize };
};
