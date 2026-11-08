import { useAuthentication } from "~/composables/useAuthentication";
import type { ApiResponse, Vendor } from "~/types/apiResponse";
import useBaseUrl from "~/composables/useBaseUrl";
import { describe, test, expect } from 'vitest';
import { registerEndpoint } from '@nuxt/test-utils/runtime';
import { readBody, setResponseStatus } from 'h3';

describe('useAuthentication', async() => {
  test('createVendor should return a valid vendor object', async() => {
    const { baseUrl } = useBaseUrl();
    let receivedBody = undefined;
    registerEndpoint(`${baseUrl.value}/vendors`, {
      method: 'POST',
      handler: async(event) => {
        receivedBody = await readBody(event);
        return { id: 1, first_name: "Tester", last_name: "Api", email: "api.tester@example.com" };
      },
      once: true
    });
    const { createUser: createVendor } = useAuthentication<Vendor>('vendor', 'vendors');
    type VendorResponse = ApiResponse<Vendor>;
    const { data, error }: VendorResponse = await createVendor("Tester", "Api", "api.tester@example.com", "1q2w3e4r");
    expect(error).toBeUndefined();
    expect(data).toMatchObject({ id: 1, first_name: "Tester", last_name: "Api", email: "api.tester@example.com" });
    expect(receivedBody).toMatchObject({
      vendor: {
        first_name: "Tester",
        last_name: "Api",
        email: "api.tester@example.com",
        password: "1q2w3e4r"
      },
    });
  });

  test('createVendor returns an error object when error is thrown', async() => {
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/vendors`, {
      method: 'POST',
      handler: async(event) => {
        setResponseStatus(event, 422);
        return { errors: 'Test error message' };
      },
      once: true
    });
    type VendorResponse = ApiResponse<Vendor>;
    const { createUser: createVendor } = useAuthentication<Vendor>('vendor', 'vendors');
    const { data, error }: VendorResponse = await createVendor("Tester", "Api", "api.tester@example.com", "1q2w3e4r");
    expect(data).toBeUndefined();
    expect(error).toBeDefined();
    expect(error?.data).toMatchObject({ errors: 'Test error message' })
  });
});