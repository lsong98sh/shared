# Author Zheng.Guanglei 
# 2020-09-16
# PAMS订单spec表里的Json数据保存了package 里所包含的item 明细，把pkg一条记录拆分成多条
def get_target_value(key, dic, tmp_list):
    """
    :param key: 目标key值
    :param dic: JSON数据
    :param tmp_list: 用于存储获取的数据
    :return: list
    """
    if not isinstance(dic, dict) or not isinstance(tmp_list, list):  # 对传入数据进行格式校验
        return 'argv[1] not an dict or argv[-1] not an list '

    if key in dic.keys():
        tmp_list.append(dic[key])  # 传入数据存在则存入tmp_list

    for value in dic.values():  # 传入数据不符合则对其value值进行遍历
        if isinstance(value, dict):
            get_target_value(key, value, tmp_list)  # 传入数据的value值是字典，则直接调用自身
        elif isinstance(value, (list, tuple)):
            _get_value(key, value, tmp_list)  # 传入数据的value值是列表或者元组，则调用_get_value


    return tmp_list


def _get_value(key, val, tmp_list):
    for val_ in val:
        if isinstance(val_, dict):
            get_target_value(key, val_, tmp_list)  # 传入数据的value值是字典，则调用get_target_value
        elif isinstance(val_, (list, tuple)):
            _get_value(key, val_, tmp_list)   # 传入数据的value值是列表或者元组，则调用自身


def check_empty_list(inputlist):
    if  inputlist == []:
        return ''
    else:
        return inputlist[0]


def if_empty_get(inputValue, defaultValue):
    if inputValue:
        return inputValue
    else:
        return defaultValue
def safe_decimal(v):
    if v == '' or v is None:
        return None;
    return v;  

#################load data######################
import json

iris = DataFrame(o.get_table('rws_pams_report_uat.dtp_pams_trans_trans_sub_order_product_spec').get_partition('ds=100031'))
result=iris[iris.spec_name=='PackageSpec']['spec_value','order_no','sub_order_prod_spec_id'].execute()
write_cache=[]
print(result)

for n in result:
    mylist=list(n) # read data
    print(mylist[0])
    pams_order_no=mylist[1]
    sub_order_prod_spec_id=mylist[2]
    py_json_dict = json.loads(mylist[0])
    #print(type(py_json_dict))
    tickets=py_json_dict["packageSpecAttributes"]   # 用list保存从json中获取的tickets信息

    for i, val in enumerate(tickets):  # 遍历item plu的list，每个josn obj单独解析
        output_list=[]
        output_list.append(pams_order_no) 
        output_list.append(i)
        output_list.append(check_empty_list(get_target_value('pluCode',val,[])))
        output_list.append(check_empty_list(get_target_value('originPrice',val,[])))
        output_list.append(check_empty_list(get_target_value('qty',val,[])))
        output_list.append(check_empty_list(get_target_value('admission',val,[])))
        output_list.append(check_empty_list(get_target_value('ageGroup',val,[])))
        output_list.append(check_empty_list(get_target_value('themeParkCode',val,[])))
        output_list.append(check_empty_list(get_target_value('ticketType',val,[])))
        output_list.append(check_empty_list(get_target_value('visualId',val,[])))
        output_list.append(sub_order_prod_spec_id)
        output_list.append(check_empty_list(get_target_value('barcode',val,[])))
        output_list.append(safe_decimal(check_empty_list(get_target_value('unitTaxAmount',val,[]))))
        output_list.append(safe_decimal(check_empty_list(get_target_value('taxAmount',val,[]))))  
        print(output_list)
        write_cache.append(output_list)
        # print(pams_order_no, i, get_target_value('pluCode',val,[])[0], check_empty_list(get_target_value('qty',val,[])))


###########Wirte Data##########
dest_table = o.get_table('rws_pams_report_uat.temp_pams_order_json_decode')
dest_table.truncate()
o.write_table('rws_pams_report_uat.temp_pams_order_json_decode', write_cache)


# table 2
iris = DataFrame(o.get_table('rws_pams_report_uat.dtp_pams_trans_trans_sub_order_product_spec').get_partition('ds=100031'))
result=iris[iris.spec_name=='TicketNumOfPax']['spec_value','order_no','sub_order_prod_spec_id'].execute()
write_cache=[]
print(result)

for n in result:
    mylist=list(n) # read data
    print(mylist[0])
    pams_order_no=mylist[1]
    sub_order_prod_spec_id=mylist[2]
    py_json_dict = json.loads(mylist[0])
    #print(type(py_json_dict))
    #tickets=py_json_dict["packageSpecAttributes"]   # 用list保存从json中获取的tickets信息

    for i, val in enumerate(py_json_dict):  # 遍历item plu的list，每个josn obj单独解析
        output_list=[]
        output_list.append(pams_order_no) 
        output_list.append(i)
        output_list.append(check_empty_list(get_target_value('plu',val,[])))
        output_list.append(check_empty_list(get_target_value('pluName',val,[])))
        output_list.append(check_empty_list(get_target_value('qty',val,[])))
        output_list.append(check_empty_list(get_target_value('packagePLU',val,[])))
        output_list.append(check_empty_list(get_target_value('packageVID',val,[])))
        output_list.append(check_empty_list(get_target_value('validFrom',val,[])))
        output_list.append(check_empty_list(get_target_value('validTo',val,[])))
        output_list.append(check_empty_list(if_empty_get(get_target_value('visualId',val,[]), get_target_value('visualID',val,[]))))
        output_list.append(sub_order_prod_spec_id)
        output_list.append(check_empty_list(get_target_value('barCode',val,[])))
        print(output_list)
        write_cache.append(output_list)
        # print(pams_order_no, i, get_target_value('pluCode',val,[])[0], check_empty_list(get_target_value('qty',val,[])))


###########Wirte Data##########
dest_table = o.get_table('rws_pams_report_uat.temp_pams_order_validdate_json_decode')
dest_table.truncate()
o.write_table('rws_pams_report_uat.temp_pams_order_validdate_json_decode', write_cache)

