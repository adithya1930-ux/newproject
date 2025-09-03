package org.apache.ofbiz.shipment.shipment;

import java.sql.Timestamp;
import org.apache.ofbiz.base.util.Debug;
import org.apache.ofbiz.base.util.UtilMisc;
import org.apache.ofbiz.base.util.UtilValidate;
import org.apache.ofbiz.entity.Delegator;
import org.apache.ofbiz.entity.GenericValue;
import org.apache.ofbiz.service.DispatchContext;
import org.apache.ofbiz.service.ServiceUtil;
import java.util.Map;

public class GoodsScheduleNoteServices {

    public static final String module = GoodsScheduleNoteServices.class.getName();

    public static Map<String, Object> createGoodsScheduleNote(DispatchContext dctx, Map<String, ? extends Object> context) {
        Delegator delegator = dctx.getDelegator();
        String orderId = (String) context.get("orderId");
        String partyId = (String) context.get("partyId");

        // Arrays coming from form (FTL table)
        String[] orderItemSeqIds = (String[]) context.get("orderItemSeqId");
        String[] productIds = (String[]) context.get("productId");
        String[] quantities = (String[]) context.get("quantity");
        String[] expectedDates = (String[]) context.get("expectedDeliveryDate");
        String[] actualDates = (String[]) context.get("actualDeliveryDate");

        try {
            if (UtilValidate.isNotEmpty(orderItemSeqIds)) {
                for (int i = 0; i < orderItemSeqIds.length; i++) {
                    String seqId = orderItemSeqIds[i];
                    String prodId = (productIds != null && productIds.length > i) ? productIds[i] : null;
                    String qty = (quantities != null && quantities.length > i) ? quantities[i] : null;

                    Timestamp expDate = null;
                    Timestamp actDate = null;
                    try {
                        if (expectedDates != null && expectedDates.length > i && UtilValidate.isNotEmpty(expectedDates[i])) {
                            expDate = Timestamp.valueOf(expectedDates[i].replace("T", " ") + ":00");
                        }
                        if (actualDates != null && actualDates.length > i && UtilValidate.isNotEmpty(actualDates[i])) {
                            actDate = Timestamp.valueOf(actualDates[i].replace("T", " ") + ":00");
                        }
                    } catch (Exception pe) {
                        Debug.logWarning("Date parse failed for item " + seqId, module);
                    }

                    // Check if GSNote already exists
                    GenericValue existing = delegator.findOne("GSNote",
                            UtilMisc.toMap("orderId", orderId, "orderItemSeqId", seqId), false);

                    if (existing != null) {
                        existing.set("productId", prodId);
                        existing.set("quantity", qty);
                        existing.set("expectedDeliveryDate", expDate);
                        existing.set("actualDeliveryDate", actDate);
                        if (partyId != null) existing.set("partyId", partyId);
                        delegator.store(existing);
                    } else {
                        GenericValue note = delegator.makeValue("GSNote");
                        note.set("orderId", orderId);
                        note.set("orderItemSeqId", seqId);
                        note.set("productId", prodId);
                        note.set("quantity", qty);
                        note.set("expectedDeliveryDate", expDate);
                        note.set("actualDeliveryDate", actDate);
                        if (partyId != null) note.set("partyId", partyId);
                        delegator.create(note);
                    }
                }
            }
 Debug.logInfo("Date parse failed for item working ", module);
            // ✅ Return success message
            return ServiceUtil.returnSuccess("Saved successfully!");

        } catch (Exception e) {
            Debug.logInfo("Date parse failed for item working ", module);
            Debug.logError(e, "Error saving Goods Schedule Notes", module);
            // ✅ Return error message
            return ServiceUtil.returnError("Not saved: " + e.getMessage());
        }
    }
}
