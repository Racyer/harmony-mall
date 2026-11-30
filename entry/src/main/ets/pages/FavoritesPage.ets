import { Product, ProductParams } from '../model/Product';
import { FavoriteService } from '../service/FavoriteService';
import { AppTheme } from '../common/theme/AppTheme';
import { RouteConstants } from '../common/constants/RouteConstants';
import { RouterUtil } from '../common/utils/RouterUtil';
import { ToastUtil } from '../common/utils/ToastUtil';
import { PageHeader } from '../components/PageHeader';
import { EmptyView } from '../components/EmptyView';
import { ProductCard } from '../components/ProductCard';

/**
 * 我的收藏页。
 * 数据全部经 FavoriteService 读写；收藏变化通过 @StorageLink + @Watch 自动刷新，
 * 支持在列表内左滑直接取消收藏，不必回到详情页。
 */
@Entry
@Component
struct FavoritesPage {
  @StorageLink('favoriteIds') @Watch('onFavoriteChanged') favoriteIdsJson: string = '[]';
  @State products: Product[] = [];

  aboutToAppear(): void {
    this.loadProducts();
  }

  /** 详情页或本页改动收藏后都会触发，保证列表与计数同步 */
  onFavoriteChanged(): void {
    this.loadProducts();
  }

  private loadProducts(): void {
    this.products = FavoriteService.getProducts();
  }

  private removeFavorite(product: Product): void {
    FavoriteService.toggle(product.id);
    ToastUtil.show('已取消收藏');
  }

  @Builder
  DeleteButton(product: Product) {
    Column() {
      Text('取消收藏')
        .fontSize(12)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Medium)
    }
    .width(80)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppTheme.DANGER)
    .borderRadius(AppTheme.RADIUS_CARD)
    .onClick(() => {
      this.removeFavorite(product);
    })
  }

  build() {
    Column() {
      PageHeader({ title: '我的收藏' })

      if (this.products.length === 0) {
        EmptyView({
          icon: '🤍',
          title: '还没有收藏商品',
          subtitle: '在商品详情页点击收藏，方便下次找到',
          actionText: '返回上一页',
          onAction: () => {
            RouterUtil.back();
          }
        })
      } else {
        Row() {
          Text(`共 ${this.products.length} 件商品`)
            .fontSize(11)
            .fontColor(AppTheme.TEXT_TERTIARY)
          Blank()
          Text('左滑可取消收藏')
            .fontSize(11)
            .fontColor(AppTheme.TEXT_TERTIARY)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 6 })

        List({ space: 10 }) {
          ForEach(this.products, (product: Product) => {
            ListItem() {
              ProductCard({
                product: product,
                onTap: () => {
                  RouterUtil.push(RouteConstants.PRODUCT_DETAIL, new ProductParams(product.id));
                }
              })
            }
            .swipeAction({ end: this.DeleteButton(product) })
          }, (product: Product) => product.id.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, bottom: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG_PAGE)
  }
}
