export const StorybookPaymentFilters = {
  mounted() {
    const payments = JSON.parse(this.el.dataset.payments);
    const form = this.el.querySelector("form");
    const result = this.el.querySelector("[data-ax-result-count]");

    this.updateCount = () => {
      const filters = new FormData(form);
      const term = filters.get("q").trim().toLowerCase();
      const from = filters.get("recorded_from");
      const through = filters.get("recorded_through");
      const count = payments.filter(({ recorded_on, search_values }) =>
        (!from || recorded_on >= from) &&
        (!through || recorded_on <= through) &&
        search_values.some(value => value.includes(term))
      ).length;

      result.textContent = `Showing ${count} ${count === 1 ? "payment" : "payments"}`;
    };

    this.el.addEventListener("storybook:payment-filter", this.updateCount);
  },

  destroyed() {
    this.el.removeEventListener("storybook:payment-filter", this.updateCount);
  }
};
