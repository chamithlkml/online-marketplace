<script setup lang="ts">
import AppHeader from '~/components/common/AppHeader.vue';
</script>

<template>
<div>
  <v-responsive>
    <v-app>
      <AppHeader />
      <v-main>
        <v-container>
          <slot />
        </v-container>
      </v-main>
    </v-app>
  </v-responsive>
</div>
</template>