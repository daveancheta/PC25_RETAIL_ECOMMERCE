library(shiny)
library(tidyverse)
library(lubridate)
library(readxl)
library(janitor)
library(plotly)

read_d1 <- function(file) read_csv(file.path("..","01_DATA","D1_PRIMARY",file),show_col_types=FALSE) |> clean_names()
orders <- read_d1("olist_orders_dataset.csv") |> mutate(order_purchase_timestamp=ymd_hms(order_purchase_timestamp,quiet=TRUE)) |> distinct(order_id,.keep_all=TRUE)
items <- read_d1("olist_order_items_dataset.csv")
payments <- read_d1("olist_order_payments_dataset.csv")
reviews <- read_d1("olist_order_reviews_dataset.csv")
products <- read_d1("olist_products_dataset.csv")
sellers <- read_d1("olist_sellers_dataset.csv")
translation <- read_d1("product_category_name_translation.csv")
leads <- read_csv(file.path("..","01_DATA","D2_SUPPLEMENTARY","olist_marketing_qualified_leads_dataset.csv"),show_col_types=FALSE) |> clean_names()
deals <- read_csv(file.path("..","01_DATA","D2_SUPPLEMENTARY","olist_closed_deals_dataset.csv"),show_col_types=FALSE) |> clean_names()

item_category <- items |> left_join(products |> select(product_id,product_category_name),by="product_id") |> left_join(translation,by="product_category_name") |> mutate(category=coalesce(product_category_name_english,product_category_name,"Unknown"))
deal_sellers <- unique(na.omit(deals$seller_id)); matched_sellers <- intersect(deal_sellers,sellers$seller_id)
lead_source <- leads |> distinct(mql_id,origin) |> mutate(origin=coalesce(origin,"Not reported"),closed=mql_id %in% deals$mql_id) |> group_by(origin) |> summarise(leads=n(),deals=sum(closed),rate=deals/leads,.groups="drop") |> arrange(desc(leads)) |> slice_head(n=12)
segment <- deals |> mutate(business_segment=coalesce(business_segment,"Not reported")) |> count(business_segment,sort=TRUE,name="deals") |> slice_head(n=12)
cpi <- read_csv(file.path("..","04_ANALYSIS","cpi_monthly_tidy.csv"),show_col_types=FALSE) |> mutate(date=as.Date(date))
cpi_fc <- read_csv(file.path("..","04_ANALYSIS","cpi_forecast_12m.csv"),show_col_types=FALSE) |> mutate(date=as.Date(date))
d4_file <- list.files(file.path("..","01_DATA","D4_VALIDATION"),pattern="\\.xlsx$",full.names=TRUE)[1]
d4 <- map_dfr(excel_sheets(d4_file),function(sh) read_excel(d4_file,sheet=sh) |> clean_names()) |> mutate(invoice_date=as.Date(invoice_date),net_value=quantity*price) |> filter(!is.na(invoice_date))
d4_month <- d4 |> mutate(month=floor_date(invoice_date,"month")) |> group_by(month) |> summarise(invoices=n_distinct(invoice),units=sum(quantity,na.rm=TRUE),sales=sum(net_value,na.rm=TRUE),.groups="drop")
d4_products <- d4 |> mutate(description=coalesce(description,"Description missing")) |> group_by(description) |> summarise(sales=sum(net_value,na.rm=TRUE),units=sum(quantity,na.rm=TRUE),.groups="drop") |> slice_max(sales,n=12,with_ties=FALSE)

pal <- list(navy="#17324D",teal="#167C78",blue="#56738F",coral="#C65D4B",slate="#65727E",grid="#E4E9ED")
theme_retail <- theme_minimal(base_size=12,base_family="Segoe UI")+theme(plot.title=element_text(face="bold",colour=pal$navy),axis.title=element_text(colour=pal$slate),panel.grid.minor=element_blank(),panel.grid.major=element_line(colour=pal$grid),plot.background=element_rect(fill="white",colour=NA),panel.background=element_rect(fill="white",colour=NA))
money <- function(x) paste0("R$ ",format(round(x,0),big.mark=",",scientific=FALSE))
metric <- function(label,value,note="") div(class="metric",div(class="metric-label",label),div(class="metric-value",value),div(class="metric-note",note))
chart <- function(title,plot,height=300) div(class="chart-panel",h3(title),plotlyOutput(plot,height=paste0(height,"px")))
plot_hover <- function(p) ggplotly(p,tooltip="text")

ui <- navbarPage(
  title=div(class="brand",span(class="mark","R"),"Retail & E-commerce Analytics"),id="tabs",
  header=tagList(tags$head(tags$style(HTML("
    body{background:#f5f7f8;color:#263746;font-family:'Segoe UI',Arial,sans-serif}.navbar{background:#17324d;border:0;border-radius:0}.navbar-default .navbar-brand,.navbar-default .navbar-nav>li>a{color:#f7f9fa}.navbar-default .navbar-nav>.active>a{background:#23445f;color:white}.brand{font-weight:650}.mark{display:inline-grid;place-items:center;width:24px;height:24px;margin-right:8px;border-radius:4px;background:#167c78;color:white}.container-fluid{max-width:1480px;padding-left:26px;padding-right:26px}.head{padding:23px 0 14px}.head h1{margin:0 0 5px;color:#17324d;font-size:27px}.head p,.note{color:#65727e}.head p{margin:0}.metric-band{display:grid;grid-template-columns:repeat(4,1fr);gap:0;margin:12px 0 18px;border-top:3px solid #167c78;background:white;box-shadow:0 2px 8px #17324d0d}.metric{padding:14px 17px;border-right:1px solid #e4e9ed;min-height:88px}.metric:last-child{border:0}.metric-label{font-size:12px;color:#65727e;margin-bottom:7px}.metric-value{font-size:23px;font-weight:650;color:#17324d}.metric-note{font-size:11px;color:#7b8790;margin-top:4px}.chart-panel{background:white;padding:13px 16px 5px;margin:0 0 17px;min-height:330px;box-shadow:0 2px 8px #17324d0a}.chart-panel h3{font-size:15px;color:#17324d;font-weight:650;margin:2px 0 8px}.filter-panel{background:#fff;padding:14px 16px;border-left:3px solid #167c78}.note{font-size:12px;margin:8px 0 17px}.tab-content{padding-top:5px}.footer{margin-top:18px;padding:12px 0;border-top:1px solid #e4e9ed;color:#7b8790;font-size:11px}@media(max-width:800px){.metric-band{grid-template-columns:repeat(2,1fr)}.metric:nth-child(2){border-right:0}.container-fluid{padding-left:13px;padding-right:13px}}@media(max-width:520px){.metric-band{grid-template-columns:1fr}.metric{border-right:0;border-bottom:1px solid #e4e9ed}.metric:last-child{border:0}}
  "))),div(class="head",h1("Retail performance, in context"),p("Olist service and sales, with separate seller-funnel, Philippine CPI, and validation views."))),
  tabPanel("Overview",sidebarLayout(
    sidebarPanel(class="filter-panel",width=3,
      dateRangeInput("date","Purchase date range",start=min(as.Date(orders$order_purchase_timestamp),na.rm=TRUE),end=max(as.Date(orders$order_purchase_timestamp),na.rm=TRUE),min=min(as.Date(orders$order_purchase_timestamp),na.rm=TRUE),max=max(as.Date(orders$order_purchase_timestamp),na.rm=TRUE)),
      selectInput("cat","Category sales chart",choices=c("All categories",sort(unique(item_category$category)))),
      helpText("The date range filters Olist order metrics and charts.")),
    mainPanel(width=9,uiOutput("kpis"),fluidRow(column(6,chart("Orders by month","orders_plot")),column(6,chart("Item price and freight","sales_plot"))),fluidRow(column(6,chart("Sales by product category","category_plot",380)),column(6,chart("Payment methods","payment_plot"))),fluidRow(column(12,chart("Review scores","review_plot",270))),div(class="note","Merchandise means item price. Payment methods can overlap when orders have split payments.")))),
  tabPanel("Seller funnel",uiOutput("funnel_kpis"),fluidRow(column(6,chart("Leads and deals by origin","lead_plot",350)),column(6,chart("Closed deals by segment","segment_plot",350))),div(class="note","Seller matching counts deal seller IDs also present in the D1 seller table; it does not measure seller performance.")),
  tabPanel("PSA CPI",chart("Philippines all-items CPI year-on-year change","cpi_plot",480),div(class="note","PSA Table 14 history runs through November 2026. Shading is the 95% forecast interval; this is not an official PSA projection.")),
  tabPanel("D4 validation",fluidRow(column(3,uiOutput("d4_kpis")),column(9,chart("Monthly transactions, units, and sales","d4_month_plot",400))),fluidRow(column(6,chart("Top item descriptions by net value","d4_product_plot",380)),column(6,div(class="chart-panel",h3("Reading this dataset"),p("Online Retail II is separate validation data. Net line value is Quantity × Price; returns can be negative."),p("D4 is not combined with Olist or PSA. Customer IDs and descriptions are left as supplied."))))),
  footer=div(class="footer","Sources: Olist marketplace and lead data; PSA Table 14; Online Retail II. Olist values are BRL; D4 uses the workbook's source currency.")
)

server <- function(input,output,session){
  ord <- reactive({req(input$date);orders |> filter(as.Date(order_purchase_timestamp)>=input$date[1],as.Date(order_purchase_timestamp)<=input$date[2])})
  ids <- reactive(ord() |> distinct(order_id))
  output$kpis <- renderUI({o<-ord();i<-items |> semi_join(o,by="order_id");p<-payments |> semi_join(o,by="order_id");r<-reviews |> semi_join(o,by="order_id");div(class="metric-band",metric("Total orders",scales::comma(n_distinct(o$order_id)),"Distinct order IDs"),metric("Merchandise sales",money(sum(i$price,na.rm=TRUE)),"Sum of item price · BRL"),metric("Average review score",sprintf("%.2f / 5",mean(r$review_score,na.rm=TRUE)),"Review records"),metric("Recorded payment value",money(sum(p$payment_value,na.rm=TRUE)),"Payment rows; split payments included"))})
  output$orders_plot <- renderPlotly({d<-ord() |> mutate(month=floor_date(order_purchase_timestamp,"month")) |> count(month,name="orders");p<-ggplot(d,aes(month,orders,text=paste0(format(month,"%b %Y"),"<br>Orders: ",scales::comma(orders))))+geom_line(colour=pal$teal,linewidth=1)+geom_point(colour=pal$navy,size=1)+labs(x=NULL,y="Distinct orders")+theme_retail;plot_hover(p)})
  output$sales_plot <- renderPlotly({d<-items |> semi_join(ids(),by="order_id") |> inner_join(ord() |> select(order_id,order_purchase_timestamp),by="order_id") |> mutate(month=floor_date(order_purchase_timestamp,"month")) |> group_by(month) |> summarise(`Item price`=sum(price,na.rm=TRUE),Freight=sum(freight_value,na.rm=TRUE),.groups="drop") |> pivot_longer(-month,names_to="type",values_to="value");p<-ggplot(d,aes(month,value,colour=type,text=paste0(format(month,"%b %Y"),"<br>",type,": R$ ",scales::comma(round(value)))))+geom_line(linewidth=1)+scale_colour_manual(values=c("Item price"=pal$navy,"Freight"=pal$teal))+labs(x=NULL,y="BRL",colour=NULL)+theme_retail;plot_hover(p)})
  output$category_plot <- renderPlotly({d<-item_category |> semi_join(ids(),by="order_id");if(!is.null(input$cat)&&input$cat!="All categories")d<-d |> filter(category==input$cat);d<-d |> group_by(category) |> summarise(sales=sum(price,na.rm=TRUE),items=n(),.groups="drop") |> slice_max(sales,n=15,with_ties=FALSE);p<-ggplot(d,aes(reorder(category,sales),sales,text=paste0(category,"<br>Item sales: R$ ",scales::comma(round(sales)),"<br>Items: ",scales::comma(items))))+geom_col(fill=pal$teal)+coord_flip()+labs(x=NULL,y="Item price (BRL)")+theme_retail;plot_hover(p)})
  output$payment_plot <- renderPlotly({d<-payments |> semi_join(ids(),by="order_id") |> group_by(payment_type) |> summarise(orders=n_distinct(order_id),value=sum(payment_value,na.rm=TRUE),.groups="drop");p<-ggplot(d,aes(reorder(payment_type,orders),orders,text=paste0(payment_type,"<br>Orders: ",scales::comma(orders),"<br>Value: R$ ",scales::comma(round(value)))))+geom_col(fill=pal$blue)+coord_flip()+labs(x=NULL,y="Distinct orders (methods overlap)")+theme_retail;plot_hover(p)})
  output$review_plot <- renderPlotly({d<-reviews |> semi_join(ids(),by="order_id") |> count(review_score,name="reviews") |> mutate(score=factor(review_score,levels=1:5));p<-ggplot(d,aes(score,reviews,text=paste0("Score ",score,"<br>Reviews: ",scales::comma(reviews))))+geom_col(fill=pal$teal)+labs(x="Score (1–5)",y="Review records")+theme_retail;plot_hover(p)})
  output$funnel_kpis <- renderUI(div(class="metric-band",metric("Qualified leads",scales::comma(n_distinct(leads$mql_id))),metric("Closed deals",scales::comma(n_distinct(deals$mql_id)),sprintf("%.1f%% of qualified leads",100*n_distinct(deals$mql_id)/n_distinct(leads$mql_id))),metric("Seller IDs matched",paste0(scales::comma(length(matched_sellers))," / ",scales::comma(length(deal_sellers))),"Deal sellers also found in D1"),metric("Seller match rate",sprintf("%.1f%%",100*length(matched_sellers)/length(deal_sellers)),"Distinct seller IDs")))
  output$lead_plot <- renderPlotly({d<-lead_source |> mutate(origin=fct_reorder(origin,leads));p<-ggplot(d,aes(origin,leads,text=paste0(origin,"<br>Leads: ",scales::comma(leads),"<br>Deals: ",scales::comma(deals),"<br>Rate: ",scales::percent(rate,accuracy=.1))))+geom_col(fill=pal$blue)+geom_point(aes(y=deals),colour=pal$coral,size=2)+coord_flip()+labs(x=NULL,y="Lead count; dots show deal count")+theme_retail;plot_hover(p)})
  output$segment_plot <- renderPlotly({p<-ggplot(segment,aes(reorder(business_segment,deals),deals,text=paste0(business_segment,"<br>Deals: ",scales::comma(deals))))+geom_col(fill=pal$teal)+coord_flip()+labs(x=NULL,y="Closed deals")+theme_retail;plot_hover(p)})
  output$cpi_plot <- renderPlotly({p<-ggplot()+geom_line(data=cpi,aes(date,value),colour=pal$navy,linewidth=.75)+geom_ribbon(data=cpi_fc,aes(date,ymin=lo95,ymax=hi95),fill=pal$teal,alpha=.14)+geom_ribbon(data=cpi_fc,aes(date,ymin=lo80,ymax=hi80),fill=pal$teal,alpha=.24)+geom_line(data=cpi_fc,aes(date,mean),colour=pal$coral,linewidth=1)+labs(x=NULL,y="Year-on-year change (%)")+theme_retail;plot_hover(p)})
  output$d4_kpis <- renderUI(div(class="metric-band",style="grid-template-columns:1fr",metric("Distinct invoices",scales::comma(n_distinct(d4$invoice))),metric("Net line value",paste(scales::comma(round(sum(d4$net_value,na.rm=TRUE))),"source currency"),"Quantity × price; returns can be negative"),metric("Countries",scales::comma(n_distinct(d4$country)))))
  output$d4_month_plot <- renderPlotly({d<-d4_month |> pivot_longer(c(invoices,units,sales),names_to="measure",values_to="value");p<-ggplot(d,aes(month,value,colour=measure,text=paste0(format(month,"%b %Y"),"<br>",measure,": ",scales::comma(round(value)))))+geom_line()+facet_wrap(~measure,scales="free_y",ncol=1)+scale_colour_manual(values=c(invoices=pal$navy,units=pal$teal,sales=pal$coral))+labs(x=NULL,y=NULL)+theme_retail+theme(legend.position="none");plot_hover(p)})
  output$d4_product_plot <- renderPlotly({p<-ggplot(d4_products,aes(reorder(description,sales),sales,text=paste0(description,"<br>Net value: ",scales::comma(round(sales,2)),"<br>Units: ",scales::comma(units))))+geom_col(fill=pal$blue)+coord_flip()+labs(x=NULL,y="Net line value (source currency)")+theme_retail;plot_hover(p)})
}
shinyApp(ui,server)
