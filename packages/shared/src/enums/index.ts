/**
 * Single source of truth for enum values shared between backend and frontend.
 * Values MUST match the PostgreSQL enums defined in schema.sql / Prisma schema.
 */

export const UserRole = {
  SUPER_ADMIN: 'super_admin',
  ADMIN: 'admin',
  STANDARD: 'standard',
} as const;
export type UserRole = (typeof UserRole)[keyof typeof UserRole];

export const TaskStatus = {
  OPEN: 'open',
  IN_PROGRESS: 'in_progress',
  TAKEN: 'taken',
  COMPLETED: 'completed',
  HIDDEN: 'hidden',
  CANCELLED: 'cancelled',
} as const;
export type TaskStatus = (typeof TaskStatus)[keyof typeof TaskStatus];

export const TaskPriority = {
  LOW: 'low',
  MEDIUM: 'medium',
  HIGH: 'high',
} as const;
export type TaskPriority = (typeof TaskPriority)[keyof typeof TaskPriority];

export const RequestStatus = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
} as const;
export type RequestStatus = (typeof RequestStatus)[keyof typeof RequestStatus];

export const TransferStatus = {
  PENDING: 'pending',
  ACCEPTED: 'accepted',
  REJECTED: 'rejected',
} as const;
export type TransferStatus = (typeof TransferStatus)[keyof typeof TransferStatus];

/** Convenience arrays (e.g. for validation / dropdowns). */
export const USER_ROLES = Object.values(UserRole);
export const TASK_STATUSES = Object.values(TaskStatus);
export const TASK_PRIORITIES = Object.values(TaskPriority);
export const REQUEST_STATUSES = Object.values(RequestStatus);
export const TRANSFER_STATUSES = Object.values(TransferStatus);
