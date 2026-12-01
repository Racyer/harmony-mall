import { CartService } from './CartService';
import { CartLine } from '../model/CartItem';
import { Order, OrderItem } from '../model/Order';
import { AppConstants } from '../common/constants/AppConstants';

/**
 * 订单服务：下单时生成商品快照，随后清空购物车中已选条目。
 */
export class OrderService {
  static getOrders(): Order[] {
    const raw: string = AppStorage.get<string>(AppConstants.ORDERS_KEY) ?? '[]';
    try {
      return JSON.parse(raw) as Order[];
    } catch (error) {
      return [];
    }
  }

  static create(lines: CartLine[], address: string, discount: number = 0): Order {
    const items: OrderItem[] = [];
    for (let i = 0; i < lines.length; i++) {
      const item: OrderItem = {
        productId: lines[i].product.id,
        name: lines[i].product.name,
        price: lines[i].product.price,
        quantity: lines[i].quantity
      };
      items.push(item);
    }
    const payable: number = Math.max(0, Math.round((CartService.total(lines) - discount) * 100) / 100);
    const order: Order = {
      id: `HM${Date.now()}`,
      items: items,
      total: payable,
      status: '待发货',
      createdAt: new Date().toLocaleString(),
      address: address,
      discount: discount
    };
    const orders: Order[] = OrderService.getOrders();
    orders.unshift(order);
    AppStorage.setOrCreate<string>(AppConstants.ORDERS_KEY, JSON.stringify(orders));
    return order;
  }

  static advance(id: string, current: string): void {
    const orders: Order[] = OrderService.getOrders();
    for (const order of orders) {
      if (order.id === id && order.status === current) {
        if (current === '待发货') {
          order.status = '待收货';
        } else if (current === '待收货') {
          order.status = '已完成';
        } else {
          return;
        }
        AppStorage.setOrCreate<string>(AppConstants.ORDERS_KEY, JSON.stringify(orders));
        return;
      }
    }
  }
}
