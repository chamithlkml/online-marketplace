export type SubNavListItemProp = {
  to?: string,
  click?: () => unknown,
};

export type SubNavLink = {
  title: string,
  value: string,
  props: SubNavListItemProp,
};

export type NavGroup = {
  name: string,
  submenu: SubNavLink[],
};