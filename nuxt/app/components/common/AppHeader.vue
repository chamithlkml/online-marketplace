<script setup lang="ts">
import { useAuthentication } from '~/composables/useAuthentication';
import type { Vendor, ApiResponse } from '~/types/apiResponse';

type VendorResponse = ApiResponse<Vendor>;
const { getUser: getVendor } = useAuthentication<Vendor>('vendor', 'vendors');
const { data: vendor, error: vendorError }: VendorResponse = await getVendor();
</script>

<template>
<v-app-bar>
  <template #prepend>
    <v-app-bar-nav-icon />
  </template>
  <v-app-bar-title><NuxtLink to="/" class="text-decoration-none">Online Marketplace</NuxtLink></v-app-bar-title>
  <v-btn v-if="vendorError" to="/vendors/sign-up">Sign Up as a Vendor</v-btn>
  <v-btn v-if="vendor" to="/vendors/dashboard">{{ vendor.first_name }}</v-btn>
</v-app-bar>
</template>