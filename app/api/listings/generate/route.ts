import {
  cixyComplete,
  cixyLlmConfigured,
  cixyTranscriptIsSensitive,
  stripCodeFences,
} from "@/lib/ai/cixy-llm";
import { aiError } from "@/lib/renoxis/ai-error";
import {
  buildListingUserPrompt,
  LISTING_SYSTEM_PROMPT,
} from "@/lib/renoxis/cixy-prompts";
import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";
import { hasServerEntitlement } from "@/lib/renoxis/entitlements";

export const maxDuration = 60;

interface ListingRequest {
  address: string;
  price: string;
  bedrooms?: string;
  bathrooms?: string;
  sqft?: string;
  lotSize?: string;
  yearBuilt?: string;
  propertyType?: string;
  features?: string;
  highlights?: string;
}

export async function POST(request: Request) {
  try {
    const supabase = await createClient();
    const {
      data: { user },
    } = await supabase.auth.getUser();

    if (!user) {
      return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
    }
    if (!(await hasServerEntitlement(user))) { // was missing await: a Promise is truthy, so the paywall never fired
      return NextResponse.json(
        {
          error:
            "Activate or renew your Renoxis seat. Access unlocks after Wallet capture or an admin beta grant.",
        },
        { status: 402 },
      );
    }

    const data: ListingRequest = await request.json();
    if (!data || typeof data.address !== 'string' || !data.address.trim() || typeof data.price !== 'string' || !data.price.trim() || Object.values(data).some(v => typeof v !== 'string' || v.length > 10000)) {
      return NextResponse.json({ error: 'Enter a valid address and price; text fields must be under 10,000 characters.' }, { status: 400 });
    }

    if (!cixyLlmConfigured()) {
      return NextResponse.json(
        { error: "Cixy’s AI providers are not configured" },
        { status: 503 },
      );
    }

    // No Wallet redeem on this route. An old note said to reserve the signup grant.
    // That grant is not a Renoxis job price. Locked jobs are email 50, offer letter
    // 100, and property lookup 0 — free (lib/renoxis/pricing.ts). There is no listing-copy
    // SKU. Do not invent one or charge locally.

    const { data: allowed, error: limitError } = await supabase.rpc('renoxis_take_ai_slot');
    if (limitError) return NextResponse.json({error:'AI request limits are unavailable. Please retry later.'},{status:503});
    if (!allowed) return NextResponse.json({error:'AI limit reached (10 per minute / 100 per day). Please try again later.'},{status:429});

    const prompt = buildListingUserPrompt(data);
    const sensitive = cixyTranscriptIsSensitive([{ content: prompt }]);

    const response = await cixyComplete({
      system: LISTING_SYSTEM_PROMPT,
      messages: [{ role: "user", content: prompt }],
      maxTokens: 1024,
      sensitive,
    });

    const listing = stripCodeFences(response.text).trim();
    if (!listing) {
      return NextResponse.json(
        { error: "Cixy returned an empty listing. Please try again." },
        { status: 502 },
      );
    }

    return NextResponse.json({ listing });
  } catch (error) {
    return aiError(error);
  }
}
