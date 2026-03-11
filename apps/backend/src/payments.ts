import Stripe from "stripe";
import { v4 as uuidv4 } from "uuid";

import { config } from "./config.js";

const stripe = config.stripeSecretKey
  ? new (Stripe as any)(config.stripeSecretKey)
  : null;

export async function createProviderPayment(
  provider: string,
  amount: number,
  currency = "INR"
) {
  if (provider === "stripe" && stripe) {
    const intent = await stripe.paymentIntents.create({
      amount,
      currency: currency.toLowerCase(),
      capture_method: "manual",
      automatic_payment_methods: {
        enabled: true
      }
    });

    return {
      providerRef: intent.id,
      status: "requires_payment_method",
      clientPayload: {
        clientSecret: intent.client_secret
      }
    };
  }

  if (
    provider === "razorpay" &&
    config.razorpayKeyId &&
    config.razorpayKeySecret
  ) {
    const response = await fetch("https://api.razorpay.com/v1/orders", {
      method: "POST",
      headers: {
        Authorization:
          "Basic " +
          Buffer.from(
            `${config.razorpayKeyId}:${config.razorpayKeySecret}`
          ).toString("base64"),
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        amount: amount * 100,
        currency,
        receipt: `foodflow_${uuidv4()}`
      })
    });

    if (!response.ok) {
      throw new Error(`Razorpay order creation failed: ${response.status}`);
    }

    const order = (await response.json()) as { id: string; status: string };
    return {
      providerRef: order.id,
      status: order.status,
      clientPayload: {
        key: config.razorpayKeyId,
        orderId: order.id,
        amount,
        currency
      }
    };
  }

  return {
    providerRef: `sandbox_${uuidv4()}`,
    status: "created",
    clientPayload: {
      sandbox: true
    }
  };
}

export async function captureProviderPayment(provider: string, providerRef: string) {
  if (provider === "stripe" && stripe && providerRef.startsWith("pi_")) {
    const intent = await stripe.paymentIntents.capture(providerRef);
    return {
      providerRef: intent.id,
      status: intent.status
    };
  }

  return {
    providerRef,
    status: "captured"
  };
}

export async function refundProviderPayment(provider: string, providerRef: string) {
  if (provider === "stripe" && stripe && providerRef.startsWith("pi_")) {
    const refund = await stripe.refunds.create({
      payment_intent: providerRef
    });
    return {
      providerRef: refund.id,
      status: refund.status ?? "pending"
    };
  }

  return {
    providerRef,
    status: "refunded"
  };
}
