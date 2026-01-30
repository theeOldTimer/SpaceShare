import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7"

serve(async (req) => {
  // 1. Initialize Supabase Client
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
  )

  try {
    // 2. Parse the JSON body sent by Safaricom
    const body = await req.json()
    console.log("Incoming M-Pesa Callback:", JSON.stringify(body))

    const callbackData = body.Body.stkCallback
    const checkoutRequestID = callbackData.CheckoutRequestID
    const resultCode = callbackData.ResultCode 
    
    // ResultCode 0 = Success, anything else = Failure
    const newStatus = resultCode === 0 ? 'completed' : 'failed'

    // 3. Extract M-Pesa Metadata (Receipt Number, Phone, etc.) if successful
    let mpesaReceipt = null;
    if (resultCode === 0 && callbackData.CallbackMetadata) {
      const items = callbackData.CallbackMetadata.Item;
      const receiptItem = items.find((item: any) => item.Name === 'MpesaReceiptNumber');
      mpesaReceipt = receiptItem ? receiptItem.Value : null;
    }

    // 4. Update the 'bookings' table
    // We update status and save the actual M-Pesa receipt for record keeping
    const { data, error } = await supabase
      .from('bookings')
      .update({ 
        status: newStatus,
        mpesa_receipt: mpesaReceipt, // Useful for customer support
        updated_at: new Date().toISOString()
      })
      .eq('checkout_request_id', checkoutRequestID)
      .select()

    if (error) {
      console.error("Supabase Update Error:", error)
      throw error
    }

    if (data.length === 0) {
      console.warn("No booking found with checkout_request_id:", checkoutRequestID)
    } else {
      console.log(`Booking ${data[0].id} updated to ${newStatus}. Receipt: ${mpesaReceipt}`)
    }

    return new Response(JSON.stringify({ message: "Callback Processed" }), { 
      status: 200, 
      headers: { "Content-Type": "application/json" } 
    })

  } catch (err) {
    console.error("Global Function Error:", err.message)
    return new Response(JSON.stringify({ error: err.message }), { 
      status: 400,
      headers: { "Content-Type": "application/json" } 
    })
  }
})