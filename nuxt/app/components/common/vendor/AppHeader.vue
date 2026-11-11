<script setup lang="ts">
import { useAuthentication } from '~/composables/useAuthentication';
import type { Vendor } from '~/types/apiResponse';

const { currentUser: vendor, fetchCurrentUser, logoutUser: logoutVendor } = useAuthentication<Vendor>('vendor', 'vendors');
await fetchCurrentUser();

const logout = async() => {
  await logoutVendor();
  return await navigateTo('/vendors/sign-in');
}
</script>

<template>
<v-app-bar>
  <template #prepend>
    <v-app-bar-nav-icon />
  </template>
  <v-app-bar-title><NuxtLink to="/" class="text-decoration-none">Online Marketplace</NuxtLink></v-app-bar-title>
  <template v-if="vendor">
    <v-btn to="/vendors/dashboard">{{ vendor.first_name }}</v-btn>
    <v-btn @click="logout">Sign Out</v-btn>
  </template>
  <template v-else>
    <v-btn to="/vendors/sign-up">Sign Up as a Vendor</v-btn>
    <v-btn to="/vendors/sign-in">Vendor Sign In</v-btn>
  </template>
</v-app-bar>
</template>
