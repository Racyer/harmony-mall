import { router } from '@kit.ArkUI';
import { Order, OrderItem, OrderListParams } from '../model/Order';
import { OrderService } from '../service/OrderService';
import { AppTheme } from '../common/theme/AppTheme';
import { PageHeader } from '../components/PageHeader';
import { EmptyView } from '../components/EmptyView';
import { RouterUtil } from '../common/utils/RouterUtil';

@Entry
@Component
struct OrderListPage {
  @StorageLink('orders') @Watch('refreshOrders') ordersJson: string = '[]';

  @State orders: Order[] = [];
  @State filter: string = '全部';

  private readonly filters: string[] = ['全部', '待发货', '待收货', '已完成'];

  aboutToAppear(): void {
    const params: OrderListParams = router.getParams() as OrderListParams;
    if (params !== undefined && params !== null && params.status.length > 0) {
      this.filter = params.status;
    }
    this.refreshOrders();
  }

  private refreshOrders(): void {
    this.orders = OrderService.getOrders();
  }

  private visibleOrders(): Order[] {
    if (this.filter === '全部') {
      return this.orders;
    }
    return this.orders.filter((order: Order) => order.status === this.filter);
  }

  private discountText(order: Order): string {
    const value: number = order.discount ?? 0;
    return value > 0 ? `-¥${value.toFixed(2)}` : '';
  }

  @Builder
  OrderCard(order: Order) {
    Column() {
      Row() {
        Text(`订单号 ${order.id}`)
          .fontSize(11)
          .fontColor(AppTheme.TEXT_TERTIARY)
        Blank()
        Text(order.status)
          .fontSize(10)
          .fontColor(AppTheme.PRIMARY)
          .backgroundColor(AppTheme.PRIMARY_LIGHT)
          .borderRadius(4)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      }
      .width('100%')

      ForEach(order.items, (item: OrderItem) => {
        Row() {
          Text(item.name)
            .fontSize(13)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          Text(`×${item.quantity}`)
            .fontSize(11)
            .fontColor(AppTheme.TEXT_SECONDARY)
          Text(`¥${item.price.toFixed(2)}`)
            .fontSize(12)
            .fontColor(AppTheme.TEXT_PRIMARY)
            .margin({ left: 10 })
        }
        .width('100%')
        .margin({ top: 10 })
      }, (item: OrderItem) => item.productId.toString())

      Divider()
        .strokeWidth(0.5)
        .color(AppTheme.BORDER)
        .margin({ top: 10, bottom: 8 })

      if (this.discountText(order).length > 0) {
        Row() {
          Text('优惠券抵扣')
            .fontSize(10)
            .fontColor(AppTheme.TEXT_TERTIARY)
          Blank()
          Text(this.discountText(order))
            .fontSize(11)
            .fontColor(AppTheme.DANGER)
        }
        .width('100%')
        .margin({ bottom: 6 })
      }

      Row() {
        Text(order.createdAt)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_TERTIARY)
        Blank()
        Text('合计 ')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_SECONDARY)
        Text(`¥${order.total.toFixed(2)}`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.DANGER)
      }
      .width('100%')

      if (order.status === '待发货' || order.status === '待收货') {
        Button(order.status === '待发货' ? '模拟发货' : '确认收货')
          .fontSize(12)
          .onClick(() => {
            OrderService.advance(order.id, order.status);
          })
      }

      Text(order.address)
        .fontSize(10)
        .fontColor(AppTheme.TEXT_TERTIARY)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 6 })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(AppTheme.RADIUS_CARD)
  }

  @Builder
  FilterBar() {
    Row() {
      ForEach(this.filters, (item: string) => {
        Text(item)
          .fontSize(12)
          .fontColor(this.filter === item ? Color.White : AppTheme.TEXT_SECONDARY)
          .backgroundColor(this.filter === item ? AppTheme.PRIMARY : Color.White)
          .borderRadius(AppTheme.RADIUS_PILL)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .onClick(() => {
            this.filter = item;
          })
      }, (item: string) => item)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10 })
    .justifyContent(FlexAlign.SpaceBetween)
  }

  build() {
    Column() {
      PageHeader({ title: '我的订单' })
      this.FilterBar()

      if (this.visibleOrders().length === 0) {
        EmptyView({
          icon: '📄',
          title: this.filter === '全部' ? '还没有订单' : `没有${this.filter}的订单`,
          subtitle: this.filter === '全部' ? '去首页挑选商品，下单后可在这里查看' : '换一个状态看看，或去首页挑选商品',
          actionText: '返回首页',
          onAction: () => {
            RouterUtil.back();
          }
        })
      } else {
        List({ space: 10 }) {
          ForEach(this.visibleOrders(), (order: Order) => {
            ListItem() {
              this.OrderCard(order)
            }
          }, (order: Order) => `${order.id}-${order.status}`)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG_PAGE)
  }
}
