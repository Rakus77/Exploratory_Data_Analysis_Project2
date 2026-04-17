# Check and install missing packages

packages <- c("dplyr", "ggplot2")
installed_pkgs <- rownames(installed.packages())
attached_pkgs <- (.packages())
missing_pkgs <- packages[!(packages %in% installed_pkgs)]
unattached_pkgs <- packages[!(packages %in% attached_pkgs)]

if (length(missing_pkgs)) {
	install.packages(missing_pkgs)
}
if(length(unattached_pkgs)>0){
	for(i in 1:length(unattached_pkgs)) {
		library( unattached_pkgs[i] , character.only = TRUE)
		
	}
}
# Create directory if it does not exist in working directory
if(!file.exists("./data")){dir.create("./data")}


# Download, unzip and read files to created directory if the files do not already exist there
f <- "./data/exdata_data_NEI_data.zip"

if(!file.exists(f)) {
	fURL <- "https://d396qusza40orc.cloudfront.net/exdata%2Fdata%2FNEI_data.zip"
	download.file(url=fURL,destfile=f)
}

if(!(file.exists("./data/exdata_data_NEI_data.zip/summarySCC_PM25.rds") && file.exists("./data/exdata_data_NEI_data.zip/Source_Classification_Code.rds"))) { 
	unzip(f, exdir = "./data", overwrite = TRUE) 
	
	SCC <- readRDS("./data/Source_Classification_Code.rds")
	NEI <- readRDS("./data/summarySCC_PM25.rds")
}


NEI_24510_06037 <- subset(x = NEI, fips == "24510" | fips == "06037")
data_vehicle <- SCC[grepl("Vehicle", SCC$SCC.Level.Two, ignore.case = TRUE),]
data_vehicle_uni <- unique(data_vehicle$SCC)
NEI_Balt_LA_Veh <- NEI_24510_06037[NEI_24510_06037$SCC %in% data_vehicle_uni,]

MD_LA <- NEI_Balt_LA_Veh %>%
	group_by(fips, year) %>%
	summarise(total_emissions = sum(Emissions), .groups = 'drop_last')

png("plot6.png", width = 480, height = 480)

t <- ggplot(data = MD_LA, aes(x = factor(year), y = total_emissions, fill = fips, )) +
	geom_bar(position = "stack",stat = "identity")+
	facet_grid(.~fips, labeller = as_labeller(c("06037" = "Los Angeles", "24510" = "Baltimore")))+
	xlab("Year")+
	ylab(expression("Motor Vehicle Emissions (tons)"))+
	ylim(0,8000)+
	labs(title = "Motor Vehicle Emissions by Year")+
	theme(plot.margin = margin(t=20,r = 20,b=20,l=20,unit="pt"),plot.title = element_text(hjust = 0.5), legend.position = "none", legend.title = element_blank())+
	scale_fill_manual(values=c("dodgerblue", "#fb4f14"))+ # change colors to dodgerblue and oriole orange for the baseball teams
	stat_summary(fun = 'sum', geom = 'text', aes(label = round(after_stat(y),0), group = MD_LA$year), vjust = -1, fontface = "bold")


print(t)

dev.off()








