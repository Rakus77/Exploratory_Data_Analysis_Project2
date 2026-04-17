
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

Balt_Emissions <- NEI_24510 %>%
	group_by(year) %>%
	summarise(Balt_E = sum(Emissions))



png("plot2.png", width = 480, height = 480)
Baltimore_Plot <- barplot(
	height = Balt_Emissions$Balt_E/(10^3),   #scaling to thousands
	names.arg = Balt_Emissions$year,
	main = "PM2.5 in Baltimore by Year",
	xlab = "Year",
	ylab = "PM 2.5 Emissions (in thousands of tons)",
	ylim = c(0,4),
	col  = c( "skyblue3" , "red3" , "green3" , "yellow3"  )
	
	
)

text( x = Baltimore_Plot, y = Balt_Emissions$Balt_E/(10^3), label = format(Balt_Emissions$Balt_E/(10^3),nsmall = 2, digits = 2), pos = 3)

dev.off()



