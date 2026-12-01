<script setup lang="ts">
import AppHeader from '~/components/common/customers/AppHeader.vue';
import FlashMessage from '~/components/common/FlashMessage.vue';
</script>

<template>
<div>
  <v-responsive>
    <v-app>
      <AppHeader />
      <v-main>
        <v-container>
          <FlashMessage />
          <slot />
        </v-container>
      </v-main>
    </v-app>
  </v-responsive>
</div>
</template>