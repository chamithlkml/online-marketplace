<script setup lang="ts">
import { useAuthentication } from '~/composables/useAuthentication';
import type { Customer } from '~/types/apiResponse';

const { currentUser: customer, fetchCurrentUser } = useAuthentication<Customer>('customer', 'customers');
await fetchCurrentUser();
</script>

<template>
<v-app-bar>
  <template #prepend>
    <v-app-bar-nav-icon />
  </template>
  <v-app-bar-title><NuxtLink to="/" class="text-decoration-none">Online Marketplace</NuxtLink></v-app-bar-title>
  <v-btn v-if="customer" to="/customers/dashboard">{{ customer.first_name }}</v-btn>
  <v-btn v-else to="/customers/sign-up">Customer Sign Up</v-btn>
</v-app-bar>
</template>
