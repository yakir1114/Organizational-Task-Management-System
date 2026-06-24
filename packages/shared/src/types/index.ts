/**
 * Shared API contract types (DTO shapes) used by both backend and frontend.
 * Keep these in sync with the API responses. Domain enums live in ../enums.
 */
import type {
  UserRole,
  TaskStatus,
  TaskPriority,
  RequestStatus,
  TransferStatus,
} from '../enums/index.js';

export interface UserDto {
  id: string;
  username: string;
  fullName: string;
  jobTitle: string | null;
  role: UserRole;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface TaskDto {
  id: string;
  title: string;
  description: string | null;
  creatorId: string;
  assigneeId: string;
  status: TaskStatus;
  priority: TaskPriority;
  dueDate: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface CommentDto {
  id: string;
  taskId: string;
  authorId: string;
  body: string;
  createdAt: string;
}

export interface AssignmentRequestDto {
  id: string;
  requesterId: string;
  targetUserId: string;
  approverId: string | null;
  title: string;
  description: string | null;
  priority: TaskPriority;
  dueDate: string | null;
  status: RequestStatus;
  createdTaskId: string | null;
  createdAt: string;
  resolvedAt: string | null;
}

export interface TaskTransferRequestDto {
  id: string;
  fromUserId: string;
  toUserId: string;
  status: TransferStatus;
  taskIds: string[];
  createdAt: string;
  resolvedAt: string | null;
}

/** A node in the org hierarchy tree (used by the visual tree view). */
export interface HierarchyNodeDto {
  user: UserDto;
  openTaskCount: number;
  children: HierarchyNodeDto[];
}

/** Standard auth payloads. */
export interface LoginRequestDto {
  username: string;
  password: string;
}

export interface LoginResponseDto {
  accessToken: string;
  user: UserDto;
}

/** JWT payload shape. */
export interface JwtPayload {
  sub: string; // user id
  username: string;
  role: UserRole;
}
