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


NEI_24510 <- subset(x = NEI, fips == "24510")
data_vehicle <- SCC[grepl("Vehicle", SCC$SCC.Level.Two, ignore.case = TRUE),]
data_vehicle_uni <- unique(data_vehicle$SCC)
NEI_Balt_Veh <- NEI_24510[NEI_24510$SCC %in% data_vehicle_uni,]


Balt_Car1 <- NEI_Balt_Veh %>%
	group_by(year) %>%
	summarise(total_emissions = sum(Emissions))



png("plot5.png", width = 480, height = 480)

s <- ggplot(data = Balt_Car1, aes(x = factor(year), y = total_emissions))+
	geom_bar(stat = "identity", fill = c("springgreen", "springgreen2", "seagreen3", "seagreen"))+
	xlab("Year")+
	ylab(expression("Vehicle Emissions in Baltimore (tons)"))+
	ylim(0,500)+
	labs(title = "Yearly Motor Vehicle Emissions in Baltimore")+
	theme(plot.margin = margin(t=20,r = 20,b=20,l=20,unit="pt"),plot.title = element_text(hjust = 0.5), legend.position = "bottom", legend.title = element_blank())+
	scale_x_discrete(breaks = unique(Balt_Car1$year))+
	geom_text(data = Balt_Car1, aes(x = factor(year), y = total_emissions, label = round(total_emissions,2) ), vjust = -1, size = 5)

print(s)

dev.off()








