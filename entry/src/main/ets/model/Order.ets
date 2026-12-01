/** 订单条目快照，商品下架后仍能展示历史订单。 */
export interface OrderItem {
  productId: number;
  name: string;
  price: number;
  quantity: number;
}

export interface Order {
  id: string;
  items: OrderItem[];
  total: number;
  status: string;
  createdAt: string;
  address: string;
  /** 优惠券抵扣金额；旧订单没有该字段，展示时按 0 处理 */
  discount?: number;
}

/** 订单列表路由参数：从个人中心的状态入口进入时带上筛选条件 */
export class OrderListParams {
  status: string = '全部';

  constructor(status: string) {
    this.status = status;
  }
}
