<script setup lang="ts">
import { useAuthentication } from '~/composables/useAuthentication';
import type { Vendor } from '~/types/apiResponse';
import type { NavGroup } from '~/types/components';
import GlidingNavigator from '~/components/common/nav/GlidingNavigator.vue';

const { currentUser: vendor, fetchCurrentUser, logoutUser: logoutVendor } = useAuthentication<Vendor>('vendor', 'vendors');
await fetchCurrentUser();

const logout = async() => {
  await logoutVendor();
  return await navigateTo('/vendors/sign-in');
}

const groups = computed<NavGroup[]>(() => [
  { name: 'Vendor', submenu: vendor.value
    ? [
        { title: 'Dashboard', value: 'dashboard', props: { to: '/vendors/dashboard' } },
        { title: 'Shops', value: 'shops', props: { to: '/vendors/shops' } },
        { title: 'Sign Out', value: 'sign-out', props: { click: logout } },
      ]
    : [
        { title: 'Sign In', value: 'sign-in', props: { to: '/vendors/sign-in' } },
        { title: 'Sign Up', value: 'sign-up', props: { to: '/vendors/sign-up' } },
      ],
  },
]);

</script>

<template>
<v-app-bar>
  <template #prepend>
    <v-app-bar-nav-icon />
  </template>
  <v-app-bar-title><NuxtLink to="/" class="text-decoration-none">Online Marketplace</NuxtLink></v-app-bar-title>
  
  <GlidingNavigator :groups="groups" />
</v-app-bar>
</template>
