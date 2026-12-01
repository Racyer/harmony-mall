import { router } from '@kit.ArkUI';
import { Product, ProductParams, SearchParams } from '../model/Product';
import { HOT_KEYWORDS } from '../data/MockData';
import { ProductService } from '../service/ProductService';
import { AppTheme } from '../common/theme/AppTheme';
import { AppConstants } from '../common/constants/AppConstants';
import { RouteConstants } from '../common/constants/RouteConstants';
import { RouterUtil } from '../common/utils/RouterUtil';
import { ProductCard } from '../components/ProductCard';
import { EmptyView } from '../components/EmptyView';

/** 搜索历史最多保留条数 */
const HISTORY_MAX: number = 10;
/** 输入防抖时长（毫秒） */
const DEBOUNCE_DELAY: number = 300;

/**
 * 搜索页。
 * 支持：输入防抖、热门关键词、搜索历史（可单条删除 / 一键清空）、空结果提示。
 * 历史仅保存关键词字符串，经 PersistentStorage 持久化，重启后仍保留。
 */
@Entry
@Component
struct SearchPage {
  @State keyword: string = '';
  @State results: Product[] = [];
  @State hasSearched: boolean = false;
  @State isSearching: boolean = false;
  @State history: string[] = [];

  private debounceTimer: number = -1;

  aboutToAppear(): void {
    this.loadHistory();
    const params: SearchParams = router.getParams() as SearchParams;
    if (params !== undefined && params !== null && params.keyword.length > 0) {
      this.keyword = params.keyword;
      this.doSearch();
    }
  }

  aboutToDisappear(): void {
    this.cancelDebounce();
  }

  private cancelDebounce(): void {
    if (this.debounceTimer !== -1) {
      clearTimeout(this.debounceTimer);
      this.debounceTimer = -1;
    }
  }

  private doSearch(): void {
    const key: string = this.keyword.trim();
    if (key.length === 0) {
      this.results = [];
      this.hasSearched = false;
      this.isSearching = false;
      return;
    }
    this.results = ProductService.search(key);
    this.hasSearched = true;
    this.isSearching = false;
  }

  /** 提交搜索：立即查询并记录历史 */
  private submitSearch(): void {
    this.cancelDebounce();
    this.doSearch();
    this.saveHistory(this.keyword);
  }

  private onKeywordChange(value: string): void {
    this.keyword = value;
    this.isSearching = value.trim().length > 0;
    this.cancelDebounce();
    this.debounceTimer = setTimeout(() => {
      this.doSearch();
      this.debounceTimer = -1;
    }, DEBOUNCE_DELAY);
  }

  private loadHistory(): void {
    const raw: string = AppStorage.get<string>(AppConstants.SEARCH_HISTORY_KEY) ?? '[]';
    try {
      this.history = JSON.parse(raw) as string[];
    } catch (error) {
      this.history = [];
    }
  }

  private saveHistory(keyword: string): void {
    const key: string = keyword.trim();
    if (key.length === 0) {
      return;
    }
    const list: string[] = this.history.filter((item: string) => item !== key);
    list.unshift(key);
    this.history = list.slice(0, HISTORY_MAX);
    AppStorage.setOrCreate<string>(AppConstants.SEARCH_HISTORY_KEY, JSON.stringify(this.history));
  }

  private removeHistory(keyword: string): void {
    this.history = this.history.filter((item: string) => item !== keyword);
    AppStorage.setOrCreate<string>(AppConstants.SEARCH_HISTORY_KEY, JSON.stringify(this.history));
  }

  private clearHistory(): void {
    this.history = [];
    AppStorage.setOrCreate<string>(AppConstants.SEARCH_HISTORY_KEY, '[]');
  }

  private searchWith(keyword: string): void {
    this.keyword = keyword;
    this.submitSearch();
  }

  @Builder
  HistorySection() {
    Column() {
      Row() {
        Text('搜索历史')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Blank()
        Text('清空')
          .fontSize(11)
          .fontColor(AppTheme.TEXT_TERTIARY)
          .onClick(() => {
            this.clearHistory();
          })
      }
      .width('100%')
      .margin({ bottom: 10 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.history, (keyword: string) => {
          Row() {
            Text(keyword)
              .fontSize(12)
              .fontColor(AppTheme.TEXT_SECONDARY)
              .onClick(() => {
                this.searchWith(keyword);
              })
            Text('✕')
              .fontSize(10)
              .fontColor(AppTheme.TEXT_TERTIARY)
              .margin({ left: 6 })
              .onClick(() => {
                this.removeHistory(keyword);
              })
          }
          .backgroundColor(AppTheme.BG_PAGE)
          .borderRadius(AppTheme.RADIUS_PILL)
          .padding({ left: 12, right: 10, top: 6, bottom: 6 })
          .margin({ right: 8, bottom: 8 })
        }, (keyword: string) => keyword)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  HotKeywords() {
    Column() {
      Text('热门搜索')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 10 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(HOT_KEYWORDS, (keyword: string) => {
          Text(keyword)
            .fontSize(12)
            .fontColor(AppTheme.TEXT_SECONDARY)
            .backgroundColor(AppTheme.BG_PAGE)
            .borderRadius(AppTheme.RADIUS_PILL)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .margin({ right: 8, bottom: 8 })
            .onClick(() => {
              this.searchWith(keyword);
            })
        }, (keyword: string) => keyword)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(32)
          .fontColor(AppTheme.TEXT_PRIMARY)
          .width(40)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            RouterUtil.back();
          })

        Search({ value: $$this.keyword, placeholder: '搜索商品名称 / 品类' })
          .width('100%')
          .height(38)
          .layoutWeight(1)
          .backgroundColor(AppTheme.BG_PLACEHOLDER)
          .placeholderColor(AppTheme.TEXT_TERTIARY)
          .onChange((value: string) => {
            this.onKeywordChange(value);
          })
          .onSubmit((value: string) => {
            this.keyword = value;
            this.submitSearch();
          })

        Text('搜索')
          .fontSize(13)
          .fontColor(AppTheme.PRIMARY)
          .padding({ left: 10 })
          .onClick(() => {
            this.submitSearch();
          })
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 4, bottom: 4 })
      .backgroundColor(Color.White)

      if (this.keyword.trim().length === 0) {
        if (this.history.length > 0) {
          this.HistorySection()
        }
        this.HotKeywords()
      } else if (this.hasSearched && !this.isSearching && this.results.length === 0) {
        EmptyView({
          icon: '🔍',
          title: '没有找到相关商品',
          subtitle: '换个关键词试试，例如“耳机”“手表”',
          actionText: '清空搜索',
          onAction: () => {
            this.keyword = '';
            this.results = [];
          }
        })
      } else if (this.isSearching && this.results.length === 0) {
        LoadingProgress()
          .width(32)
          .height(32)
          .margin({ top: 32 })
      } else {
        List({ space: 10 }) {
          ListItem() {
            Text(`找到 ${this.results.length} 件商品`)
              .fontSize(11)
              .fontColor(AppTheme.TEXT_TERTIARY)
              .width('100%')
              .padding({ top: 8, bottom: 2 })
          }

          ForEach(this.results, (product: Product) => {
            ListItem() {
              ProductCard({
                product: product,
                onTap: () => {
                  RouterUtil.push(RouteConstants.PRODUCT_DETAIL, new ProductParams(product.id));
                }
              })
            }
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
