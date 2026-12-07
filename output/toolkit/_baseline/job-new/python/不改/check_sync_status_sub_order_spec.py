import time
import datetime
dd = args['bizdate']
print(dd)
result=-1

iris = DataFrame(o.get_table('rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec').get_partition('ds='+dd))
result=iris.count().execute()
print('Today sync task status: ', result)

while result <= 0:
    result=iris.count().execute()
    if result > 0:
        print("Completed Successfully")
    elif datetime.datetime.now().hour >=23:
        print("Task Timeout!")
        raise RuntimeError('Task Timeout!')
    else:
        print("Waiting [rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec] Sync task to complete...")
        time.sleep(600)
