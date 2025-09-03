

<#-- Safe defaults -->
<#assign orderHeader = orderHeader!{} >
<#assign orderHeaderAndRoles = orderHeaderAndRoles!{} >
<#assign shipGroups = shipGroups![] >
<#assign goodsNotes = goodsNotes![] >

<!-- Add Font Awesome CDN in your page head -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
<style>
    /* Smooth page load */
    body { 
        opacity: 0; 
        animation: fadeIn 0.6s ease-in forwards; 
        background: #f4f7fb;
    }
    @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }

    /* Card container */
    .card {
        max-width: 1100px;
        margin: 30px auto;
        padding: 25px 35px;
        border-radius: 14px;
        background: #fff;
        box-shadow: 0 6px 20px rgba(0,0,0,0.08);
        animation: fadeInUp 0.8s ease-out;
    }
    @keyframes fadeInUp { 
        0% { opacity: 0; transform: translateY(30px); } 
        100% { opacity: 1; transform: translateY(0); } 
    }

    .card h2 {
        text-align: center;
        font-size: 24px;
        font-weight: 700;
        color: #0d47a1;
        margin-bottom: 18px;
    }
    .card h3 {
        font-size: 18px;
        font-weight: 600;
        margin: 20px 0 12px;
        color: #1565c0;
        border-bottom: 2px solid #e3f2fd;
        padding-bottom: 5px;
    }

    /* Form layout */
    .form-row {
        display: flex;
        flex-wrap: wrap;
        gap: 18px;
        margin-bottom: 16px;
    }
    .form-row div {
        flex: 1;
        min-width: 220px;
    }

    label {
        font-size: 13px;
        font-weight: 600;
        margin-bottom: 5px;
        display: block;
        color: #0d47a1;
    }

    input[type="text"], input[type="date"], 
    input[type="datetime-local"], select {
        width: 100%;
        padding: 8px 10px;
        border: 1px solid #cfd8dc;
        border-radius: 6px;
        font-size: 13px;
        background: #fafafa;
        transition: all 0.3s ease;
    }
    input:focus, select:focus {
        border-color: #1976d2;
        background: #fff;
        box-shadow: 0 0 6px rgba(25,118,210,0.3);
        transform: scale(1.01);
    }

    /* Buttons */
    .flip-btn {
        background: #1976d2;
        color: #fff;
        padding: 12px 28px;
        border: none;
        border-radius: 6px;
        cursor: pointer;
        font-weight: 600;
        font-size: 14px;
        transition: background 0.3s, transform 0.2s;
    }
    .flip-btn:hover {
        background: #1565c0;
        transform: translateY(-2px);
    }

    button[type="submit"] {
        background: #02236cff;
        color: #fff;
        padding: 12px 28px;
        border: none;
        border-radius: 6px;
        cursor: pointer;
        font-size: 14px;
        font-weight: 600;
        transition: background 0.3s, transform 0.2s;
    }
    button[type="submit"]:hover {
        background: #0587c8ff;
        transform: translateY(-2px);
    }

    /* Tables */
    .table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 12px;
        font-size: 13px;
    }
    .table th, .table td {
        border: 1px solid #e0e0e0;
        padding: 10px;
        text-align: center;
    }
    .table th {
        background: #0553a2ff;
        color: #fff;
        font-weight: 600;
        font-size: 13px;
    }
    .table tr:nth-child(even) { background: #f9f9f9; }

    /* Messages */
    .success-msg {
        background: #e8f5e9;
        border: 1px solid #c8e6c9;
        color: #022a6aff;
        padding: 8px 12px;
        border-radius: 6px;
        margin-bottom: 12px;
        font-size: 13px;
    }
    .error-msg {
        background: #ffebee;
        border: 1px solid #ffcdd2;
        color: #c62828;
        padding: 8px 12px;
        border-radius: 6px;
        margin-bottom: 12px;
        font-size: 13px;
    }

    /* Order row (for actual delivery inputs) */
    .order-row {
        display: flex;
        align-items: center;
        gap: 12px;
        margin: 10px 0;
        padding: 10px;
        background: #f5f9ff;
        border-radius: 6px;
        border: 1px solid #e3f2fd;
    }
    .order-row span {
        font-size: 13px;
        font-weight: 500;
        color: #0d47a1;
    }
</style>


<div class="card">
    <h2>Good Schedule Note</h2>

    <#-- Messages -->
    <#if requestAttributes.EVENT_MESSAGE??>
        <div style="color:green;font-weight:bold;">${requestAttributes.EVENT_MESSAGE}</div>
    </#if>
    <#if requestAttributes.ERROR_MESSAGE??>
        <div style="color:red;font-weight:bold;">${requestAttributes.ERROR_MESSAGE}</div>
    </#if>

    <!-- Search PO -->
    <form method="get" action="${request.getContextPath()}/control/createGoodScheduleNote">
        <div class="form-row">
            <div>
                <input type="text" name="orderId" placeholder="Enter PO Number"/>
            </div>
            <div>
                <button type="submit" class="flip-btn">
                    <span class="front">Search</span>
                    <span class="back"><i class="fas fa-search"></i></span>
                </button>
            </div>
        </div>
    </form>

    <!-- Save Actual Delivery -->
    <form method="post" action="${request.getContextPath()}/control/updateGoodScheduleNote">
        <div class="form-row">
            <div>
                <label><b>PO Number</b></label>
                <input type="text" readonly value="${orderHeader.orderId!}"/>
                <input type="hidden" name="orderId" value="${orderHeader.orderId!}"/>
            </div>
            <div>
                <label><b>Supplier/Customer</b></label>
                <input type="text" readonly value="${partyId!} - ${partyName!}"/>
            </div>
        </div>

        <h3>Order Items</h3>
        <table class="table">
            <thead>
                <tr>
                    <th>Item Seq</th>
                    <th>Order ID</th>
                    <th>Product</th>
                    <th>Quantity</th>
                    <th>Estimated Delivery Date</th>
                </tr>
            </thead>
            <tbody>
                <#list orderItems as it>
                    <#assign note = goodsNotes?filter(n -> n.orderItemSeqId == it.orderItemSeqId)?first!{} >
                    <#assign prod = delegator.findOne("Product", {"productId": it.productId}, false) >
                    <tr>
                        <td>${it.orderItemSeqId!}</td>
                        <td>${it.orderId!}</td>
                        <td>${prod.productName!} (${it.productId!})</td>
                        <td>${it.quantity!}</td>
                        <td>${it.estimatedDeliveryDate!}</td>
                    </tr>
                </#list>
                <#if orderItems?size == 0>
                    <tr>
                        <td colspan="5"><i>No items found for this order.</i></td>
                    </tr>
                </#if>
            </tbody>
        </table>
    </form>
<form method="post" action="<@ofbizUrl>createGoodsScheduleNote</@ofbizUrl>">
    <#list orderItems as it>
        <div class="order-row">
            <!-- Hidden primary keys -->
            <input type="hidden" name="orderId" value="${orderHeader.orderId!}"/>
            <input type="hidden" name="orderItemSeqId" value="${it.orderItemSeqId!}"/>
            <input type="hidden" name="productId" value="${it.productId!}"/>
            <input type="hidden" name="expectedDeliveryDate" value="${it.estimatedDeliveryDate!}"/>

            <!-- Show Product & Qty -->
            <span>${it.productId!} (${it.quantity!})</span>

            <!-- Input for Actual Delivery Date -->
            <input type="datetime-local" name="actualDeliveryDate"/>
        </div>
    </#list>

    <!-- Submit -->
    <button type="submit">Save All</button>
</form>

<#-- Show message -->
<#if responseMessage??>
    <div style="padding:10px; margin-bottom:10px;
                background-color: ${responseMessage?starts_with('Saved')?then('#d4edda', '#f8d7da')};
                color: ${responseMessage?starts_with('Saved')?then('#155724', '#721c24')};
                border-radius:5px;">
        ${responseMessage}
    </div>
</#if>
