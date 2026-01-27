#!/Library/Frameworks/R.framework/Resources/Rscript

suppressPackageStartupMessages({
library(ggplot2)
library(gridExtra)
library(RColorBrewer)
library(argparse)
library(data.table)
})

parser <- ArgumentParser(description='Adding social distance measures')

parser$add_argument('--inPath',  help=' the input path of table of x-y coordinates of flies')


args <- parser$parse_args()

dirPath = args$inPath
if (!dir.exists(dirPath)){
        stop(paste0("'",dirPath,"' ,  the directory does not exit!"))
}

if  (Sys.info()["sysname"]=="Windows"){
        df<- read.table( file=paste0(dirPath,"//FinalTable.dist.csv"),header=T,sep=",",stringsAsFactors = F)
}else{
        df<- read.table( file=paste0(dirPath,"FinalTable.dist.csv"),header=T,sep=",",stringsAsFactors = F)
}

df<- read.table( file="FinalTable.dist.csv",header=T,sep=",",stringsAsFactors = F)

df$sex <- ifelse(
  grepl("female", df$condition, ignore.case = T),
  "female",
  ifelse(grepl("male", df$condition), "male", NA)
)

## Number of flies per body length
m.bl = sqrt(median(df$areas[df$sex == "male" & df$areas<200])/base::pi)*2
f.bl = sqrt(median(df$areas[df$sex == "female"& df$areas<200])/base::pi)*2

within.fx = function(id){
  tmp = df[df$fly_no ==id,]
  
  tmp.d=as.matrix(dist(subset(tmp,select=c(x_coor,y_coor)),upper=T))
  bl = ifelse(tmp$sex[1] == "female",f.bl,m.bl)
  tmp$Within1 =  apply(tmp.d,2, function(x){ sum(I(x < bl & x > 0 )) } )
  tmp$Within2 =  apply(tmp.d,2, function(x){ sum(I(x < 2*bl & x > 0 )) } )
  tmp$Within3 =  apply(tmp.d,2, function(x){ sum(I(x < 3*bl & x > 0 )) } )
  tmp$Within4 =  apply(tmp.d,2, function(x){ sum(I(x < 4*bl & x > 0 )) } )
  tmp$med_dist = apply(tmp.d,2, function(x){ median(x[x>0])} )
  
  return(tmp)
  
}

df = rbindlist(lapply(unique(df$fly_no), function(x) within.fx(x)))

df$av_clust = rowMeans(subset(df,select=c(dist1,dist2,dist3)),na.rm=T)

write.table(df,file=paste0(dirPath,"FinalTable.soc.csv"),row.names=F,sep=",",quote=FALSE)

cat("\n\n * ----  Successfuly completed!  ---- *\n\n")
