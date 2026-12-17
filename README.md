# Gongwen

[简体中文](README-zh.md) | English

Gongwen (公文) is a Typst package for creating Chinese official documents with proper formatting according to GB/T 9704—2012 national standard.

## Features

- **Standard compliance**: Follows GB/T 9704—2012 formatting requirements
- **Complete document structure**: Supports 版头 (header), 主体 (body), and 版记 (footer) sections
- **Joint documents**: Supports multi-organization documents with proper formatting
- **Automatic pagination**: Alternating page number positions (odd/even pages)
- **Flexible parameters**: All fields optional, with sensible defaults
- **Specific formats**: Supports letter format (`han`), order format (`mingling`), and meeting minutes format (`jiyao`)

## Installation

Add to your Typst project:

```typst
#import "@local/gongwen:0.1.0": gongwen
```

Or use locally:

```typst
#import "src/lib.typ": gongwen
```

## Quick Start

```typst
#import "@local/gongwen:0.1.0": gongwen

#show: gongwen.with(
  org: "Example Organization",
  title: "Document Title",
  to: "Recipients",
  fawenzihao: "Example发〔2026〕1号",
  fawenjigou: "Example Organization",
  chengwenriqi: "2026年3月24日",
)

This is the document body content with proper formatting.
```

## Parameters

### Header Section (版头)
| Parameter | Type | Description |
|-----------|------|-------------|
| `fenhao` | string | 份号 (6-digit number) |
| `miji` | string | 密级 (e.g., "绝密★30年") |
| `jinji` | string | 紧急程度 (e.g., "特急") |
| `org` | string/array | 发文机关标志 |
| `fawenzihao` | string | 发文字号 |
| `qianfaren` | string/array | 签发人 |

### Body Section (主体)
| Parameter | Type | Description |
|-----------|------|-------------|
| `title` | string | 标题 |
| `to` | string/array | 主送机关 |
| `body` | content | 正文 |
| `fujian` | string/array | 附件说明 |
| `fawenjigou` | string/array | 发文机关署名 |
| `chengwenriqi` | string | 成文日期 |
| `fuzhu` | string | 附注 |

### Footer Section (版记)
| Parameter | Type | Description |
|-----------|------|-------------|
| `chaosong` | string/array | 抄送机关 |
| `yinfajiguan` | string | 印发机关 |
| `yinfariqi` | string | 印发日期 |

## Specific Formats

### Letter Format (函)

```typst
#import "@local/gongwen:0.1.0": han

#show: han.with(
  org: "Example Municipal People's Government",
  title: "Letter on Assisting with Testing Work",
  to: "Example Provincial Department of Education",
  fenhao: "000001",
  miji: "机密★1年",
  jinji: "特急",
  fawenzihao: "示例政函〔2026〕12号",
  fawenjigou: "Example Municipal People's Government",
  chengwenriqi: "2026年12月17日",
  chaosong: ("Example Provincial Department of Education",),
)

Body content.
```

- Organization mark starts 30 mm from the top edge; two 170 mm red double lines are centered: 4 mm below the mark (thick above, thin below) and 20 mm above the bottom edge (thin above, thick below)
- Classification, urgency, and copy number align flush left of the type area; document number aligns flush right
- No page number on the first page; the footer keeps only the cc list (no issuing office, date, or separator lines)

### Order Format (命令/令)

```typst
#import "@local/gongwen:0.1.0": mingling

#show: mingling.with(
  org: "Example Municipal People's Government",
  ling: "令", // or "命令"
  linghao: "第 1 号",
  zhiwu: "市长",
  qianzhang: image("seal.png", width: 40mm),
  chengwenriqi: "2026年12月17日",
)

Body content.
```

The mark starts 20 mm below the type area top; the order number is two blank lines below the mark and the body two blank lines below the number; the signature seal sits two blank lines below the body, 4 characters from the right edge, with the signer's title 2 characters to its left and vertically centered on the seal; the date is one blank line below the seal, 4 characters from the right edge.

### Meeting Minutes Format (纪要)

```typst
#import "@local/gongwen:0.1.0": jiyao

#show: jiyao.with(
  org: "Example Municipal People's Government Executive Meeting", // "纪要" is appended
  chuxi: ("Attendee A", "Attendee B"),
  qingjia: ("Absentee A",),
  liexi: ("Observer A",),
)

Body content.
```

The mark starts 35 mm below the type area top. Attendee, leave, and observer lists use 黑体 for the labels and 仿宋 for names, two characters from the left, one blank line after the body, with wrapped lines aligned to the first name after the colon.

## Font Requirements

The package requires the following fonts:
- **Times New Roman** + **FandolSong** (fallback SimSun) - Organization names, titles (red), page numbers
- **FandolFang R** (fallback FangSong) - Body text
- **FandolHei** (fallback SimHei) - 份号/密级/紧急程度
- **FandolKai** (fallback KaiTi) - 签发人姓名

## License

MIT License - see [LICENSE](LICENSE) for details.
