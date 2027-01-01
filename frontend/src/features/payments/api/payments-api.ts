import {
  fetchAllPages,
  fetchData,
  fetchPage,
  mutateData,
} from "@/lib/api/pagination.ts";
import type { PageParams } from "@/lib/types/api.ts";
import type {
  PaymentCreateRequest,
  PaymentResponse,
  PaymentUpdateRequest,
} from "../types/index.ts";

const BASE = "/api/v1/payments";

export function getPayments(params?: PageParams) {
  return fetchPage<PaymentResponse>(BASE, params);
}

/** Every payment the caller may see, read page after page. */
export function getAllPayments(signal?: AbortSignal) {
  return fetchAllPages<PaymentResponse>(BASE, {}, { signal });
}

export function getAllMosquePayments(mosqueId: string, signal?: AbortSignal) {
  return fetchAllPages<PaymentResponse>(`${BASE}/mosque/${mosqueId}`, {}, { signal });
}

export function getPayment(id: string) {
  return fetchData<PaymentResponse>(`${BASE}/${id}`);
}

export function getMosquePayments(mosqueId: string, params?: PageParams) {
  return fetchPage<PaymentResponse>(`${BASE}/mosque/${mosqueId}`, params);
}

export function createPayment(body: PaymentCreateRequest) {
  return mutateData<PaymentResponse>(BASE, {
    method: "POST",
    body: JSON.stringify(body),
  });
}

export function updatePayment(id: string, body: PaymentUpdateRequest) {
  return mutateData<PaymentResponse>(`${BASE}/${id}`, {
    method: "PUT",
    body: JSON.stringify(body),
  });
}
