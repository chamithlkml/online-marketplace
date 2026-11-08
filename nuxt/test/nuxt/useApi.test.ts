import type { ApiResponse } from "~/types/apiResponse";
import { useApi } from "~/composables/useApi";
import useBaseUrl from "~/composables/useBaseUrl";
import { describe, test, expect } from 'vitest';
import { registerEndpoint } from '@nuxt/test-utils/runtime';
import { readBody, setResponseStatus } from 'h3';

describe('useApi', async() => {
  test('callApi returning successful response', async() => {
    const { callApi } = useApi('vendor');
    const { baseUrl } = useBaseUrl();
    let receivedBody: undefined | object = undefined;
    registerEndpoint(`${baseUrl.value}/test`, {
      method: 'POST',
      handler: async(event) => {
        receivedBody = await readBody(event);
        return { test: 'test-field' };
      },
      once: true,
    });

    const body = { param: 'test' };
    type TestBody = {
      param: string;
    };
    type TestBodyResponse = ApiResponse<TestBody>;
    const { data, error }: TestBodyResponse = await callApi<TestBody>('/test', 'POST', {}, body);
    expect(receivedBody).toEqual(body);
    expect(data).toEqual({ test: 'test-field' });
    expect(error).toBeUndefined();
  });

  test('callApi returns error response', async() => {
    const { callApi } = useApi('vendor');
    const { baseUrl } = useBaseUrl();
    let receivedBody: undefined | object = undefined;
    registerEndpoint(`${baseUrl.value}/error`, {
      method: 'POST',
      handler: async(event) => {
        receivedBody = await readBody(event);
        setResponseStatus(event, 422);
        return { errors: 'Test error message' };
      },
      once: true,
    });

    type TestBody = {
      param: string;
    };
    type TestBodyResponse = ApiResponse<TestBody>;
    const body = { param: 'test' };
    const { data, error }: TestBodyResponse = await callApi<TestBody>('/error', 'POST', {}, body);
    expect(receivedBody).toEqual(body);
    expect(data).toBeUndefined();
    expect(error?.status).toBe(422);
    expect(error?.data).toEqual({ errors: 'Test error message' });
  });
});
