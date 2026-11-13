// One-time demo payments. No customers, saved cards, or database writes.
Deno.serve(async (request: Request) => {
	const respond = (body: unknown, status = 200) => Response.json(body, { status });
	if (request.method !== 'POST') return respond({ error: 'Use POST.' }, 405);
	try {
		const stripeKey = Deno.env.get('STRIPE_SECRET_KEY') ?? '';
		if (!stripeKey.startsWith('sk_test_')) {
			return respond({ error: 'Configure the Stripe test secret key in Supabase.' }, 503);
		}
		const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
		const publishableKeys = JSON.parse(Deno.env.get('SUPABASE_PUBLISHABLE_KEYS') ?? '{}');
		const apiKey = publishableKeys.default ?? Deno.env.get('SUPABASE_ANON_KEY');
		const authorization = request.headers.get('Authorization') ?? '';
		if (!authorization.startsWith('Bearer ')) {
			return respond({ error: 'Sign in before paying.' }, 401);
		}
		const headers = { apikey: apiKey, Authorization: authorization };
		const userResponse = await fetch(`${supabaseUrl}/auth/v1/user`, { headers });
		if (!userResponse.ok) return respond({ error: 'Sign in again before paying.' }, 401);
		const user = await userResponse.json();
		const { amountMinor: expectedAmount, couponCode } = await request.json();
		if (!Number.isSafeInteger(expectedAmount)) {
			return respond({ error: 'Invalid payment request.' }, 400);
		}
		if (couponCode != null && (typeof couponCode !== 'string' ||
			!/^[a-z0-9_-]{1,64}$/.test(couponCode.trim().toLowerCase()))) {
			return respond({ code: 'invalidCoupon', error: 'Invalid coupon code.' }, 400);
		}
		// Read current prices and quantities using the user's RLS permissions.
		const query = new URLSearchParams({
			select: 'quantity,product:products!inner(id,price_minor)',
			user_id: `eq.${user.id}`,
			order: 'product_id',
		});
		const cartResponse = await fetch(`${supabaseUrl}/rest/v1/cart_items?${query}`, { headers });
		if (!cartResponse.ok) {
			const error = await cartResponse.json().catch(() => null);
			console.error('Cart lookup failed', {
				status: cartResponse.status,
				code: error?.code,
				message: error?.message,
			});
			return respond({ error: 'Could not load your cart. Please try again.' }, 502);
		}
		const items = await cartResponse.json();
		if (!Array.isArray(items) || items.length === 0) {
			return respond({ error: 'Your cart is empty.' }, 400);
		}
		let amount = 0;
		for (const item of items) {
			if (!Number.isSafeInteger(item.quantity) || item.quantity < 1 ||
				!Number.isSafeInteger(item.product?.price_minor) || item.product.price_minor < 0) {
				return respond({ error: 'Your cart contains an invalid item.' }, 400);
			}
			const lineTotal = item.quantity * item.product.price_minor;
			amount += lineTotal;
			if (!Number.isSafeInteger(lineTotal) || !Number.isSafeInteger(amount)) {
				return respond({ error: 'Invalid cart total.' }, 400);
			}
		}
		// Only the code comes from the client. Product and percentage come from the DB.
		let appliedCode: string | null = null;
		if (couponCode != null) {
			appliedCode = couponCode.trim().toLowerCase();
			const couponQuery = new URLSearchParams({
				select: 'product_id,discount_percentage',
				code: `eq.${appliedCode}`,
			});
			const couponResponse = await fetch(`${supabaseUrl}/rest/v1/coupons?${couponQuery}`, { headers });
			if (!couponResponse.ok) {
				return respond({ error: 'Could not check the coupon. Please try again.' }, 502);
			}
			const coupons = await couponResponse.json();
			const coupon = Array.isArray(coupons) && coupons.length === 1 ? coupons[0] : null;
			if (!coupon || !Number.isSafeInteger(coupon.discount_percentage) ||
				coupon.discount_percentage < 1 || coupon.discount_percentage > 100) {
				return respond({ code: 'invalidCoupon', error: 'This coupon is no longer valid.' }, 400);
			}
			const eligibleItems = items.filter((item) => item.product.id === coupon.product_id);
			if (eligibleItems.length === 0) {
				return respond({ code: 'invalidCoupon', error: 'The coupon product is not in your cart.' }, 400);
			}
			const eligibleTotal = eligibleItems.reduce((sum, item) => sum + item.quantity * item.product.price_minor, 0);
			const discountNumerator = eligibleTotal * coupon.discount_percentage + 50;
			if (!Number.isSafeInteger(discountNumerator)) {
				return respond({ error: 'Invalid coupon discount.' }, 400);
			}
			// Match Dart's integer rounding on the product's full line total.
			amount -= Math.floor(discountNumerator / 100);
		}
		// Demo fees: 8% on discounted merchandise, excluding shipping.
		// Keep these rules in sync with CheckoutTotals in the Flutter app.
		const taxPercentage = 8;
		const shippingFeeMinor = 499;
		const taxNumerator = amount * taxPercentage + 50;
		if (!Number.isSafeInteger(taxNumerator)) {
			return respond({ error: 'Invalid tax total.' }, 400);
		}
		const taxMinor = Math.floor(taxNumerator / 100);
		const shippingMinor = shippingFeeMinor;
		amount += taxMinor + shippingMinor;
		if (amount !== expectedAmount) {
			return respond({ code: 'cartTotalChanged', error: 'Your cart or coupon changed. Refresh before paying.' }, 409);
		}
		if (!Number.isSafeInteger(amount) || amount < 50 || amount > 99999999) {
			return respond({ code: 'amountOutOfRange', error: 'The demo payment total must be between $0.50 and $999,999.99.' }, 400);
		}
		const paymentBody = new URLSearchParams({
			amount: String(amount),
			currency: 'usd',
			description: 'Lenvilo demo checkout',
			'metadata[user_id]': user.id,
		});
		if (appliedCode != null) paymentBody.set('metadata[coupon_code]', appliedCode);
		const stripeResponse = await fetch('https://api.stripe.com/v1/payment_intents', {
			method: 'POST',
			headers: {
				Authorization: `Bearer ${stripeKey}`,
				'Content-Type': 'application/x-www-form-urlencoded',
			},
			body: paymentBody,
		});
		if (!stripeResponse.ok) {
			const body = await stripeResponse.json().catch(() => null);
			const error = body?.error;
			console.error('Stripe payment creation failed', {
				status: stripeResponse.status,
				type: error?.type,
				code: error?.code,
				param: error?.param,
				message: typeof error?.message === 'string'
					? error.message.replace(/(?:sk|rk|pk)_(?:test|live)_\S+/g, '[redacted]')
					: undefined,
				requestId: stripeResponse.headers.get('request-id'),
			});
			return respond({ error: 'Could not start the Stripe test payment. Please try again.' }, 502);
		}
		const payment = await stripeResponse.json();
		return respond({
			id: payment.id,
			clientSecret: payment.client_secret,
			amountMinor: payment.amount,
			currency: payment.currency,
		});
	} catch (error) {
		console.error('Payment function failed', {
			name: error instanceof Error ? error.name : 'UnknownError',
		});
		return respond({ error: 'Could not start payment. Please try again.' }, 500);
	}
});
