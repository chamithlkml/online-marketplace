import { describe, test, expect, vi } from 'vitest';
import { mountSuspended } from '@nuxt/test-utils/runtime';
import { VAutocomplete } from 'vuetify/components';
import CreateProduct from '~/components/common/vendors/products/CreateProduct.vue';
import type { Category } from '~/types/apiResponse';

const categories: Category[] = [
  { id: 1, category_id: null, name: 'Food', slug: 'food', position: null },
  { id: 2, category_id: null, name: 'Toys', slug: 'toys', position: null },
];

const mountForm = () => mountSuspended(CreateProduct, {
  props: { categories, formDisabled: false },
});

describe('CreateProduct', () => {
  test('shows only the category, title and description fields', async() => {
    const wrapper = await mountForm();

    const labels = wrapper.findAll('.v-input .v-label.v-field-label').map(l => l.text());
    expect([...new Set(labels)]).toEqual(['Category', 'Title', 'Description']);
    expect(wrapper.findAll('.v-input')).toHaveLength(3);
  });

  test('fills the category autocomplete from the categories prop', async() => {
    const wrapper = await mountForm();

    const autocomplete = wrapper.findComponent(VAutocomplete);
    expect(autocomplete.props('items')).toEqual(categories);
    expect(autocomplete.props('itemTitle')).toBe('name');
    expect(autocomplete.props('itemValue')).toBe('id');
  });

  test('typing in the category field filters the options', async() => {
    // The test DOM has no visualViewport, which Vuetify's overlay reads when the menu opens.
    vi.stubGlobal('visualViewport', new EventTarget());
    const wrapper = await mountForm();
    const input = wrapper.find('[data-testid="product-category-autocomplete"] input');

    await input.trigger('focus');
    await input.setValue('toy');

    await vi.waitFor(() => {
      const options = [...document.querySelectorAll('.v-overlay .v-list-item-title')].map(o => o.textContent);
      expect(options).toEqual(['Toys']);
    });
    wrapper.unmount();
    vi.unstubAllGlobals();
  });

  test('shows required messages for an empty form and does not emit submit', async() => {
    const wrapper = await mountForm();

    await wrapper.find('form').trigger('submit');

    await vi.waitFor(() => {
      expect(wrapper.text()).toContain('Category is required');
      expect(wrapper.text()).toContain('Title is required');
    });
    expect(wrapper.emitted('submit')).toBeUndefined();
  });

  test('emits submit with the values and disables the form', async() => {
    const wrapper = await mountForm();

    await wrapper.findComponent(VAutocomplete).setValue(2);
    await wrapper.find('[data-testid="product-title-input"] input').setValue('Robot');
    await wrapper.find('[data-testid="product-description-input"] textarea').setValue('A toy robot');
    await wrapper.find('form').trigger('submit');

    await vi.waitFor(() => {
      expect(wrapper.emitted('submit')?.[0]).toEqual([
        { category_id: 2, title: 'Robot', description: 'A toy robot' },
      ]);
      expect(wrapper.emitted('update:formDisabled')?.[0]).toEqual([true]);
    });
  });

  test('Cancel is disabled while the product is being saved', async() => {
    const wrapper = await mountSuspended(CreateProduct, { props: { categories, formDisabled: true } });

    expect(wrapper.find('[data-testid="create-product-cancel"]').attributes('disabled')).toBeDefined();
  });

  test('emits cancel when Cancel is clicked', async() => {
    const wrapper = await mountForm();

    await wrapper.find('[data-testid="create-product-cancel"]').trigger('click');

    expect(wrapper.emitted('cancel')).toHaveLength(1);
  });
});
