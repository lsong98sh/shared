select gst_rate, count(*) as count_rows, max(invoice_date) as max_date, min(invoice_date) as min_date
from dtp_pams_agent_agent_buyer_created_tax_invoice
where ds <> -1
group by gst_rate;