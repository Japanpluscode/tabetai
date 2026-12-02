/** discountAmount = floor(billTotal * percent / 100), integer yen. */
export function discountFor(billTotal: number, percent: number): { discountAmount: number; payable: number } {
  const discountAmount = Math.floor((billTotal * percent) / 100);
  return { discountAmount, payable: billTotal - discountAmount };
}

