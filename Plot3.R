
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


# # Create directory if it does not exist in working directory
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


Balt_Emissions_Type <- NEI_24510 %>%
	group_by(type, year) %>%
	summarise(Balt_E_T = sum(Emissions), .groups = 'drop_last')





png("plot3.png", width = 480, height = 480)

p <- ggplot(data = Balt_Emissions_Type, aes(x = factor(year), y = Balt_E_T,
				       fill = type, label =  round(Balt_E_T, 2 )))+
	geom_bar(stat = "identity")+
	ggtitle(expression("PM"[2.5]~ "Emissions in Baltimore by pollutant source by year"))+
	theme(plot.title = element_text(hjust = 0.5),axis.text.x = element_text(size = 7))+
	facet_grid(.~type)+
	xlab("Year")+
	ylab(expression("Baltimore PM"[2.5]~"Emissions (tons)"))+
	geom_label(aes(label = round(Balt_E_T,0)),fill = "transparent", text.color = "black", fontface = "bold", size = 2.5, linewidth = NA, nudge_y = 50)

print(p)

dev.off()









