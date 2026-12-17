#import "@preview/pointless-size:0.1.2": zh, zihao

// 红色分隔线
#let red-separator() = {
  place(
    top + left,
    dx: 0pt,
    dy: -4mm,
    line(length: 100%, stroke: 1pt + red),
  )
}

// 版记分隔线（首末粗线 0.35mm，中间细线 0.25mm）
#let banji-separator(thick: false) = {
  line(length: 100%, stroke: if thick { 0.35mm } else { 0.25mm })
}

// 公文主体函数
#let gongwen(
  org: "", // 发文机关标志
  title: "", // 标题
  to: "", // 主送机关：字符串或数组
  fenhao: none, // 份号：6位3号阿拉伯数字
  miji: none, // 密级和保密期限：如"绝密★30年"
  jinji: none, // 紧急程度：如"特急"、"加急"
  fawenzihao: none, // 发文字号：如"国办发〔2025〕1号"
  qianfaren: none, // 签发人：字符串（单个）如"张三" 或 数组（多个）如("张三", "李四")
  fujian: none, // 附件说明：字符串或数组，如("附件：1. XXXXX", "附件：2. YYYYY")
  fawenjigou: "", // 发文机关署名：字符串或数组（联合行文）
  chengwenriqi: "", // 成文日期：字符串格式，如"2025年3月23日"
  fuzhu: none, // 附注
  chaosong: none, // 抄送机关：字符串或数组，如("各食堂", "各餐厅")
  yinfajiguan: "", // 印发机关
  yinfariqi: "", // 印发日期：字符串格式，如"2025年3月23日"
  body, // 正文内容
) = {
  // 页面设置：根据GB/T 9704—2012
  // 天头（上白边）为37mm±1mm，订口（左白边）为28mm±1mm
  set page(
    paper: "a4",
    margin: (top: 3.7cm, bottom: 3.5cm, left: 2.8cm, right: 2.6cm),
  )

  show: it => {
    set page(
      footer-descent: 6.5mm,
      footer: context {
        // 页码：4号半角宋体，单页码居右空一字，双页码居左空一字
        set text(
          size: zh(4),
          font: ("Times New Roman", "FandolSong", "SimSun"),
          top-edge: 0.8em,
          bottom-edge: -0.2em,
          tracking: 0pt,
        )
        let page-num = counter(page).display()
        let page-int = int(page-num)
        if calc.rem(page-int, 2) == 0 {
          align(left, pad(left: 1em)[— #page-num —])
        } else {
          align(right, pad(right: 1em)[— #page-num —])
        }
      },
    )
    it
  }

  set text(
    font: ("Times New Roman", "FandolFang R", "FangSong"),
    size: zh(3),
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    tracking: -0.23pt,
  )
  set par(
    justify: true,
    leading: 225mm / 22 - 1em,
    spacing: 0pt,
  )

  // 将 none 转换为空字符串，方便后续统一判断
  if org == none { org = "" }
  if title == none { title = "" }
  if to == none { to = "" }
  if fawenzihao == none { fawenzihao = "" }
  if qianfaren == none { qianfaren = "" }
  if fujian == none { fujian = "" }
  if fawenjigou == none { fawenjigou = "" }
  if chengwenriqi == none { chengwenriqi = "" }
  if fuzhu == none { fuzhu = "" }
  if chaosong == none { chaosong = "" }
  if yinfajiguan == none { yinfajiguan = "" }
  if yinfariqi == none { yinfariqi = "" }
  if fenhao == none { fenhao = "" }
  if miji == none { miji = "" }
  if jinji == none { jinji = "" }

  // 过滤数组中的空字符串，如果只剩一个元素就转换为字符串
  if type(org) == array {
    org = org.filter(x => x != "")
    if org.len() == 1 { org = org.first() }
  }
  if type(to) == array {
    to = to.filter(x => x != "")
    if to.len() == 1 { to = to.first() }
  }
  if type(qianfaren) == array {
    qianfaren = qianfaren.filter(x => x != "")
    if qianfaren.len() == 1 { qianfaren = qianfaren.first() }
  }
  if type(fujian) == array {
    fujian = fujian.filter(x => x != "")
    if fujian.len() == 1 { fujian = fujian.first() }
  }
  if type(fawenjigou) == array {
    fawenjigou = fawenjigou.filter(x => x != "")
    if fawenjigou.len() == 1 { fawenjigou = fawenjigou.first() }
  }
  if type(chaosong) == array {
    chaosong = chaosong.filter(x => x != "")
    if chaosong.len() == 1 { chaosong = chaosong.first() }
  }

  // ===== 版头部分 =====

  // 份号、密级、紧急程度（左上角，浮动定位）
  if fenhao != "" or miji != "" or jinji != "" {
    place(
      top + left,
      dx: 0pt,
      dy: 0pt,
    )[
      #set par(justify: false, leading: 225mm / 22 - 1em, spacing: 225mm / 22 - 1em)
      #if fenhao != "" {
        align(left)[#text(size: zh(3), font: ("Times New Roman", "FandolHei", "SimHei"))[#fenhao]]
      } else {
        []
      }
      #if miji != "" {
        align(left)[#text(size: zh(3), font: ("Times New Roman", "FandolHei", "SimHei"))[#miji]]
      } else {
        []
      }
      #if jinji != "" {
        align(left)[#text(size: zh(3), font: ("Times New Roman", "FandolHei", "SimHei"))[#jinji]]
      } else {
        []
      }
    ]
  }

  // 发文机关标志（红色，居中，上边缘至版心上边缘为35mm）

  if org != "" {
    v(35mm)

    if type(org) == array {
      // 多个机关联合行文：机关垂直排列，"文件"在右边居中
      // 使用 context 计算最长的机关名称宽度，并实现分散对齐
      align(center)[
        #context {
          let widths = org.map(j => {
            measure(text(
              size: 55pt,
              font: ("Times New Roman", "FandolSong", "SimSun"),
            )[#j]).width
          })

          let max-width = if widths.len() == 0 { 0pt } else {
            calc.max(..widths)
          }

          grid(
            columns: (max-width, auto),
            gutter: 1em,
            stack(
              dir: ttb,
              spacing: 1em,
              ..org.map(j => block(
                width: max-width,
                align(right)[#text(
                  size: 55pt,
                  font: ("Times New Roman", "FandolSong", "SimSun"),
                  fill: red,
                )[*#j* #linebreak(justify: true)]],
              )),
            ),
            align(horizon)[#align(left)[#text(
              size: 55pt,
              font: ("Times New Roman", "FandolSong", "SimSun"),
              fill: red,
            )[*文件*]]],
          )
        }
      ]
    } else {
      // 单个机关：若机关名称过长，自动缩小字号，保证"文件"与机关名称同行
      context {
        let org-text = org + "文件"
        let fs = 55pt
        let w = measure(text(size: fs, font: (
          "Times New Roman",
          "FandolSong",
          "SimSun",
        ))[*#org-text*]).width
        if w > 156mm { fs = fs * (156mm / w) }
        align(center, text(
          size: fs,
          font: ("Times New Roman", "FandolSong", "SimSun"),
          fill: red,
        )[*#org-text*])
      }
    }
  }

  // 发文字号和签发人

  if fawenzihao != "" or qianfaren != "" {
    v(2 * 225mm / 22 - 1pt) // 下空二行位置
    if qianfaren != "" {
      grid(
        columns: (1fr, 1fr),
        gutter: 0pt,
        align: (left + bottom, right + bottom),
        if fawenzihao != "" {
          align(left, pad(left: 1em)[#text(size: zh(3))[#fawenzihao]])
        } else {
          []
        },
        if qianfaren != "" {
          align(right, pad(right: 1em, block({
            set par(justify: false, leading: 1.4em, spacing: 0pt)
            let names = if type(qianfaren) == array { qianfaren } else { (qianfaren,) }
            let rows = ()
            for i in range(calc.ceil(names.len() / 2)) {
              let pair = names.slice(i * 2, calc.min(i * 2 + 2, names.len()))
              let sep = if i == 0 { [*签发人：*] } else { [#h(4em)] }
              let names-content = pair
                .enumerate()
                .map(((j, nm)) => {
                  if j == 0 { [#text(size: zh(3), font: ("Times New Roman", "FandolKai", "KaiTi"))[#nm]] } else {
                    [　#text(size: zh(3), font: ("Times New Roman", "FandolKai", "KaiTi"))[#nm]]
                  }
                })
                .join()
              rows.push([#sep#names-content])
            }
            align(left, rows.join(linebreak()))
          })))
        } else {
          []
        },
      )
    } else {
      // 没有签发人，发文字号居中
      if fawenzihao != "" {
        align(center)[#text(size: zh(3))[#fawenzihao]]
      }
    }
  }
  // 版头中的红色分隔线（只要版头有任何一个元素就显示）
  if org != "" or fawenzihao != "" or qianfaren != "" {
    v(4mm + 0.7pt)
    line(length: 100%, stroke: 1pt + red)
    v(2 * 225mm / 22 - 1pt) // 红色分隔线下空二行编排标题
  }

  // ===== 主体部分 =====

  // 标题（红色分隔线下空二行位置）
  if title != "" {
    [#align(center)[
      #text(size: zh(2), font: ("Times New Roman", "FandolSong", "SimSun"))[*#title*]
    ]]
  }

  // 主送机关（标题下空一行位置，居左顶格）

  if to != "" {
    v(225mm / 22) // 标题下空一行位置
    [#align(left)[
      #if type(to) == array {
        [#to.join("，")：]
      } else {
        [#to：]
      }
    ]]
  }

  // 正文（3号仿宋体，每个自然段左空二字，回行顶格）
  // 行距 = 225mm/22（每面 22 行）；段间距与行距一致，不额外空行
  set par(
    leading: 225mm / 22 - 1em,
    spacing: 225mm / 22 - 1em,
    first-line-indent: (amount: 2em, all: true),
  )

  body

  set par(
    spacing: 0pt,
    first-line-indent: (amount: 0em, all: true),
  )

  // 附件说明
  if fujian != "" {
    v(1em - 1pt) // 正文下空一行（正文段后自带一个行间隙）
    if type(fujian) == array {
      // 多个附件，每个单独一行；回行与名称首字对齐
      for (i, f) in fujian.enumerate() {
        if i > 0 { v(225mm / 22 - 1em) }
        align(left, pad(left: 2em)[#par(hanging-indent: 4em, first-line-indent: 0em)[#text(size: zh(3))[#f]]])
      }
    } else {
      // 单个附件
      align(left, pad(left: 2em)[#par(hanging-indent: 3em, first-line-indent: 0em)[#text(size: zh(3))[#fujian]]])
    }
  }

  // 发文机关署名、成文日期和印章
  if fawenjigou != "" or chengwenriqi != "" {
    // 正文（或附件说明）下空一行
    if fujian != "" {
      v(225mm / 22)
    } else {
      v(1em - 1pt)
    }

    context {
      // 加盖印章版式（GB/T 9704 7.3.5.1）：
      // 成文日期右空四字；发文机关署名以成文日期为准居中编排在其上方（联合行文时各署名逐行居中）
      let sigs = if type(fawenjigou) == array {
        fawenjigou
      } else if fawenjigou != "" {
        (fawenjigou,)
      } else {
        ()
      }
      let date = chengwenriqi
      let sig-nodes = sigs.map(s => text(size: zh(3))[#s])
      let date-node = if date != "" { text(size: zh(3))[#date] } else { none }
      let sig-w = if sig-nodes.len() > 0 { calc.max(..sig-nodes.map(n => measure(n).width)) } else { 0pt }
      let date-w = if date-node != none { measure(date-node).width } else { 0pt }
      // 署名长于日期时，为保证成文日期仍右空四字，额外增加右侧空距
      let extra = if date-node != none { calc.max(0pt, (sig-w - date-w) / 2) } else { 0pt }
      let cells = ()
      cells.push(..sig-nodes.map(n => align(center, n)))
      if date-node != none { cells.push(align(center, date-node)) }
      align(right, pad(right: 4em + extra, grid(
        columns: (auto,),
        row-gutter: 225mm / 22 - 1em,
        ..cells,
      )))
    }
  }

  // 附注
  if fuzhu != "" {
    v(225mm / 22 - 1em) // 成文日期下一行
    align(left)[#par(first-line-indent: (amount: 2em, all: true), spacing: 0pt)[#text(size: zh(3))[（#fuzhu）]]]
  }

  // ===== 版记部分 =====

  // 版记分隔线和内容（没有版记要素时不要生成空块，避免占用正文页面高度）
  if chaosong != "" or yinfajiguan != "" or yinfariqi != "" {
    v(1fr)
    block(width: 100%, breakable: false)[
      #v(1em)

      // 首条分隔线（粗线）
      #banji-separator(thick: true)
      #v(2mm)

      // 抄送机关
      #if chaosong != "" {
        [#block(inset: (left: 1em, right: 1em))[
          #set text(size: zh(4))
          #par(
            hanging-indent: 3em,
            first-line-indent: 0em,
          )[抄送：#if type(chaosong) == array { chaosong.join("，") } else { chaosong }。]
        ]]

        v(2mm)
        // 中间分隔线（细线）
        banji-separator(thick: false)
        v(2mm)
      }

      // 印发机关和印发日期

      #grid(
        columns: (1fr, 1fr),
        gutter: 0pt,
        if yinfajiguan != "" {
          align(left)[#text(size: zh(4))[#h(1em)#yinfajiguan]]
        } else {
          []
        },
        if yinfariqi != "" {
          align(right)[#text(size: zh(4))[#yinfariqi\印发#h(1em)]]
        } else {
          []
        },
      )
      #v(2mm)
      // 末条分隔线（粗线）
      #banji-separator(thick: true)
    ]
  }
}

// ===== 特定格式（GB/T 9704—2012 第 10 章）=====

// 信函格式红色双线：线长 170mm，居中；上粗下细 / 上细下粗
#let shuangxian(thick-top: true) = {
  let thick = 0.35mm
  let thin = 0.2mm
  block(width: 170mm, {
    line(length: 100%, stroke: (thickness: if thick-top { thick } else { thin }, paint: red))
    v(1mm)
    line(length: 100%, stroke: (thickness: if thick-top { thin } else { thick }, paint: red))
  })
}

// 信函格式（GB/T 9704—2012 10.1）
// 发文机关标志上边缘至上页边 30mm；红色双线长 170mm 居中，
// 上线位于发文机关标志下 4mm，下线距下页边 20mm；首页不显示页码；
// 版记不印发印发机关、印发日期和分隔线，只保留抄送机关并置于版心最下方。
#let han(
  org: "", // 发文机关标志（联合行文时只使用主办机关标志）
  title: "",
  to: "",
  fenhao: none,
  miji: none,
  jinji: none,
  fawenzihao: none,
  fujian: none,
  fawenjigou: "",
  chengwenriqi: "",
  fuzhu: none,
  chaosong: none,
  body,
) = {
  let linepitch = 225mm / 22

  set page(
    paper: "a4",
    margin: (top: 3.0cm, bottom: 3.5cm, left: 2.8cm, right: 2.6cm),
    foreground: context {
      // 第二条红色双线（上细下粗），距下页边 20mm，仅首页显示
      if counter(page).get().first() == 1 {
        place(bottom + left, dx: 20mm, dy: -20mm, shuangxian(thick-top: false))
      }
    },
  )

  show: it => {
    set page(
      footer-descent: 6.5mm,
      footer: context {
        // 首页不显示页码
        if counter(page).get().first() != 1 {
          set text(
            size: zh(4),
            font: ("Times New Roman", "FandolSong", "SimSun"),
            top-edge: 0.8em,
            bottom-edge: -0.2em,
            tracking: 0pt,
          )
          let page-num = counter(page).display()
          let page-int = int(page-num)
          if calc.rem(page-int, 2) == 0 {
            align(left, pad(left: 1em)[— #page-num —])
          } else {
            align(right, pad(right: 1em)[— #page-num —])
          }
        }
      },
    )
    it
  }

  set text(
    font: ("Times New Roman", "FandolFang R", "FangSong"),
    size: zh(3),
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    tracking: -0.23pt,
  )
  set par(justify: true, leading: linepitch - 1em, spacing: 0pt)

  if org == none { org = "" }
  if title == none { title = "" }
  if to == none { to = "" }
  if fawenzihao == none { fawenzihao = "" }
  if fujian == none { fujian = "" }
  if fawenjigou == none { fawenjigou = "" }
  if chengwenriqi == none { chengwenriqi = "" }
  if fuzhu == none { fuzhu = "" }
  if chaosong == none { chaosong = "" }
  if fenhao == none { fenhao = "" }
  if miji == none { miji = "" }
  if jinji == none { jinji = "" }

  // 联合行文时使用主办机关标志
  if type(org) == array {
    org = org.filter(x => x != "")
    org = if org.len() > 0 { org.first() } else { "" }
  }
  if type(to) == array {
    to = to.filter(x => x != "")
    if to.len() == 1 { to = to.first() }
  }
  if type(fujian) == array {
    fujian = fujian.filter(x => x != "")
    if fujian.len() == 1 { fujian = fujian.first() }
  }
  if type(fawenjigou) == array {
    fawenjigou = fawenjigou.filter(x => x != "")
    if fawenjigou.len() == 1 { fawenjigou = fawenjigou.first() }
  }
  if type(chaosong) == array {
    chaosong = chaosong.filter(x => x != "")
    if chaosong.len() == 1 { chaosong = chaosong.first() }
  }

  // 发文机关标志：上边缘至上页边 30mm（页面内容区顶边），居中，红色小标宋
  if org != "" {
    context {
      let fs = 40pt
      let font-chain = ("Times New Roman", "FandolSong", "SimSun")
      let w = measure(text(size: fs, font: font-chain)[*#org*]).width
      if w > 170mm { fs = fs * (170mm / w) }
      align(center, text(size: fs, font: font-chain, fill: red)[*#org*])
    }
  }

  // 第一条红色双线（上粗下细）：发文机关标志下 4mm，线长 170mm 居中（版心左缘外 8mm）
  v(4mm)
  block(width: 100%, height: 0pt, place(top + left, dx: -8mm, shuangxian(thick-top: true)))

  // 份号、密级和保密期限、紧急程度（顶格居版心左边缘）与发文字号（顶格居版心右边缘）
  // 均在第一条红色双线下，第一个要素距线 3 号汉字高度的 7/8
  let has-header = fenhao != "" or miji != "" or jinji != "" or fawenzihao != ""
  if has-header {
    v(16pt * 7 / 8)
    grid(
      columns: (1fr, 1fr),
      align: (left + top, right + top),
      {
        set text(font: ("Times New Roman", "FandolHei", "SimHei"))
        let items = ()
        if fenhao != "" { items.push(fenhao) }
        if miji != "" { items.push(miji) }
        if jinji != "" { items.push(jinji) }
        if items.len() > 0 {
          stack(dir: ttb, spacing: linepitch - 1em, ..items.map(x => text(size: zh(3))[#x]))
        }
      },
      if fawenzihao != "" {
        align(right, text(size: zh(3))[#fawenzihao])
      } else {
        []
      },
    )
  }

  // 标题：与其上最后一个要素相距二行，居中编排
  if title != "" {
    v(2 * linepitch)
    align(center, text(size: zh(2), font: ("Times New Roman", "FandolSong", "SimSun"))[*#title*])
  }

  // 主送机关
  if to != "" {
    if title != "" { v(linepitch) }
    align(left)[#if type(to) == array { to.join("，") } else { to }：]
  }

  // 正文
  set par(
    leading: linepitch - 1em,
    spacing: linepitch - 1em,
    first-line-indent: (amount: 2em, all: true),
  )
  body
  set par(spacing: 0pt, first-line-indent: (amount: 0em, all: true))

  // 附件说明
  if fujian != "" {
    v(1em - 1pt)
    if type(fujian) == array {
      for (i, f) in fujian.enumerate() {
        if i > 0 { v(linepitch - 1em) }
        align(left, pad(left: 2em)[#par(hanging-indent: 4em, first-line-indent: 0em)[#text(size: zh(3))[#f]]])
      }
    } else {
      align(left, pad(left: 2em)[#par(hanging-indent: 3em, first-line-indent: 0em)[#text(size: zh(3))[#fujian]]])
    }
  }

  // 发文机关署名、成文日期（加盖印章版式：日期右空四字，署名以日期为准居中）
  if fawenjigou != "" or chengwenriqi != "" {
    if fujian != "" { v(linepitch) } else { v(1em - 1pt) }
    context {
      let sigs = if type(fawenjigou) == array {
        fawenjigou
      } else if fawenjigou != "" {
        (fawenjigou,)
      } else {
        ()
      }
      let date = chengwenriqi
      let sig-nodes = sigs.map(s => text(size: zh(3))[#s])
      let date-node = if date != "" { text(size: zh(3))[#date] } else { none }
      let sig-w = if sig-nodes.len() > 0 { calc.max(..sig-nodes.map(n => measure(n).width)) } else { 0pt }
      let date-w = if date-node != none { measure(date-node).width } else { 0pt }
      let extra = if date-node != none { calc.max(0pt, (sig-w - date-w) / 2) } else { 0pt }
      let cells = ()
      cells.push(..sig-nodes.map(n => align(center, n)))
      if date-node != none { cells.push(align(center, date-node)) }
      align(right, pad(right: 4em + extra, grid(
        columns: (auto,),
        row-gutter: linepitch - 1em,
        ..cells,
      )))
    }
  }

  // 附注
  if fuzhu != "" {
    v(linepitch - 1em)
    align(left)[#par(first-line-indent: (amount: 2em, all: true), spacing: 0pt)[#text(size: zh(3))[（#fuzhu）]]]
  }

  // 版记（信函格式）：不加印发机关、印发日期和分隔线，仅抄送机关置于版心最下方
  if chaosong != "" {
    v(1fr)
    block(width: 100%, breakable: false, inset: (left: 1em, right: 1em), {
      set text(size: zh(4))
      set par(justify: false, first-line-indent: 0em, spacing: 0pt, leading: 0.6em)
      par(hanging-indent: 3em)[抄送：#if type(chaosong) == array { chaosong.join("，") } else { chaosong }。]
    })
  }
}

// 命令（令）格式（GB/T 9704—2012 10.2）
// 发文机关标志为主办机关全称加"命令"或"令"，上边缘至版心上边缘 20mm；
// 标志下空二行编排令号，令号下空二行编排正文；
// 正文下空二行右空四字加盖签发人签名章，签名章左空二字标注签发人职务，
// 以签名章为准上下居中；签名章下空一行右空四字编排成文日期。
#let mingling(
  org: "", // 发文机关全称
  ling: "令", // "令" 或 "命令"
  linghao: "", // 令号，如"第 1 号"
  zhiwu: none, // 签发人职务，如"部长"
  qianzhang: none, // 签发人签名章（内容或图片），如 image("seal.png", width: 40mm)
  chengwenriqi: "", // 成文日期
  body,
) = {
  let linepitch = 225mm / 22

  set page(
    paper: "a4",
    margin: (top: 3.7cm, bottom: 3.5cm, left: 2.8cm, right: 2.6cm),
  )

  show: it => {
    set page(
      footer-descent: 6.5mm,
      footer: context {
        set text(
          size: zh(4),
          font: ("Times New Roman", "FandolSong", "SimSun"),
          top-edge: 0.8em,
          bottom-edge: -0.2em,
          tracking: 0pt,
        )
        let page-num = counter(page).display()
        let page-int = int(page-num)
        if calc.rem(page-int, 2) == 0 {
          align(left, pad(left: 1em)[— #page-num —])
        } else {
          align(right, pad(right: 1em)[— #page-num —])
        }
      },
    )
    it
  }

  set text(
    font: ("Times New Roman", "FandolFang R", "FangSong"),
    size: zh(3),
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    tracking: -0.23pt,
  )
  set par(justify: true, leading: linepitch - 1em, spacing: 0pt)

  if org == none { org = "" }
  if ling == none { ling = "令" }
  if linghao == none { linghao = "" }
  if chengwenriqi == none { chengwenriqi = "" }

  // 发文机关标志：上边缘至版心上边缘 20mm，居中，红色小标宋
  if org != "" {
    v(20mm)
    context {
      let font-chain = ("Times New Roman", "FandolSong", "SimSun")
      let txt = org + ling
      let fs = 55pt
      let w = measure(text(size: fs, font: font-chain)[*#txt*]).width
      if w > 156mm { fs = fs * (156mm / w) }
      align(center, text(size: fs, font: font-chain, fill: red)[*#txt*])
    }
  }

  // 令号：标志下空二行，居中
  if linghao != "" {
    v(2 * linepitch)
    align(center, text(size: zh(3))[#linghao])
  }

  // 正文：令号下空二行（减去正文段间距，使墨迹间距为二行）
  if linghao != "" or org != "" {
    v(2 * linepitch - (linepitch - 1em))
  }
  set par(
    leading: linepitch - 1em,
    spacing: linepitch - 1em,
    first-line-indent: (amount: 2em, all: true),
  )
  body
  set par(spacing: 0pt, first-line-indent: (amount: 0em, all: true))

  // 签发人职务、签名章和成文日期（GB/T 9704 7.3.5.3）
  if zhiwu != none or qianzhang != none or chengwenriqi != "" {
    v(2 * linepitch - (linepitch - 1em)) // 正文下空二行（减去段间距）
    if zhiwu != none or qianzhang != none {
      align(right, pad(right: 4em, grid(
        columns: (auto, auto),
        column-gutter: 2em,
        align: horizon,
        if zhiwu != none { text(size: zh(3))[#zhiwu] } else { [] }, if qianzhang != none { qianzhang } else { [] },
      )))
    }
    if chengwenriqi != "" {
      if zhiwu != none or qianzhang != none {
        v(linepitch) // 签名章下空一行
      }
      align(right, pad(right: 4em, text(size: zh(3))[#chengwenriqi]))
    }
  }
}

// 纪要格式（GB/T 9704—2012 10.3）
// 纪要标志由"×××××纪要"组成，上边缘至版心上边缘 35mm，居中，红色小标宋；
// 出席、请假、列席人员名单用 3 号黑体标注"出席/请假/列席："，冒号后 3 号仿宋，
// 在正文或附件说明下空一行左空二字编排，回行与冒号后首字对齐。
#let jiyao(
  org: "", // 纪要标志前缀，自动补"纪要"，如 org: "×××市政府常务会议"
  title: "",
  fujian: none,
  chuxi: none, // 出席人员：字符串或数组
  qingjia: none, // 请假人员
  liexi: none, // 列席人员
  body,
) = {
  let linepitch = 225mm / 22

  set page(
    paper: "a4",
    margin: (top: 3.7cm, bottom: 3.5cm, left: 2.8cm, right: 2.6cm),
  )

  show: it => {
    set page(
      footer-descent: 6.5mm,
      footer: context {
        set text(
          size: zh(4),
          font: ("Times New Roman", "FandolSong", "SimSun"),
          top-edge: 0.8em,
          bottom-edge: -0.2em,
          tracking: 0pt,
        )
        let page-num = counter(page).display()
        let page-int = int(page-num)
        if calc.rem(page-int, 2) == 0 {
          align(left, pad(left: 1em)[— #page-num —])
        } else {
          align(right, pad(right: 1em)[— #page-num —])
        }
      },
    )
    it
  }

  set text(
    font: ("Times New Roman", "FandolFang R", "FangSong"),
    size: zh(3),
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    tracking: -0.23pt,
  )
  set par(justify: true, leading: linepitch - 1em, spacing: 0pt)

  if org == none { org = "" }
  if title == none { title = "" }
  if fujian == none { fujian = "" }
  if type(fujian) == array {
    fujian = fujian.filter(x => x != "")
    if fujian.len() == 1 { fujian = fujian.first() }
  }

  // 纪要标志：上边缘至版心上边缘 35mm，居中，红色小标宋
  if org != "" {
    v(35mm)
    context {
      let font-chain = ("Times New Roman", "FandolSong", "SimSun")
      let txt = org + "纪要"
      let fs = 50pt
      let w = measure(text(size: fs, font: font-chain)[*#txt*]).width
      if w > 156mm { fs = fs * (156mm / w) }
      align(center, text(size: fs, font: font-chain, fill: red)[*#txt*])
    }
  }

  // 标题（可选，居中，2 号小标宋）
  if title != "" {
    v(2 * linepitch)
    align(center, text(size: zh(2), font: ("Times New Roman", "FandolSong", "SimSun"))[*#title*])
  }

  // 正文
  if org != "" or title != "" {
    v(1em) // 与下文段间距相加后恰为一行
  }
  set par(
    leading: linepitch - 1em,
    spacing: linepitch - 1em,
    first-line-indent: (amount: 2em, all: true),
  )
  body
  set par(spacing: 0pt, first-line-indent: (amount: 0em, all: true))

  // 附件说明
  if fujian != "" {
    v(1em - 1pt)
    if type(fujian) == array {
      for (i, f) in fujian.enumerate() {
        if i > 0 { v(linepitch - 1em) }
        align(left, pad(left: 2em)[#par(hanging-indent: 4em, first-line-indent: 0em)[#text(size: zh(3))[#f]]])
      }
    } else {
      align(left, pad(left: 2em)[#par(hanging-indent: 3em, first-line-indent: 0em)[#text(size: zh(3))[#fujian]]])
    }
  }

  // 出席、请假、列席人员名单
  if chuxi != none or qingjia != none or liexi != none {
    if fujian != "" { v(linepitch) } else { v(1em - 1pt) }
    let hei = ("Times New Roman", "FandolHei", "SimHei")
    let fang = ("Times New Roman", "FandolFang R", "FangSong")
    let label(x) = text(size: zh(3), font: hei)[#x：]
    let names(x) = text(size: zh(3), font: fang)[#if type(x) == array { x.join("、") } else { x }]
    block(width: 100%, inset: (left: 2em), {
      set par(
        justify: true,
        leading: linepitch - 1em,
        spacing: linepitch - 1em,
        first-line-indent: 0em,
        hanging-indent: 3em,
      )
      if chuxi != none { par[#label("出席")#names(chuxi)] }
      if qingjia != none { par[#label("请假")#names(qingjia)] }
      if liexi != none { par[#label("列席")#names(liexi)] }
    })
  }
}
