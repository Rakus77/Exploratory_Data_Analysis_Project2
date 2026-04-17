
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

########## Begin code for plot 1 ############

# Sum the emissions by year

emis <- NEI %>%
	group_by(year) %>%
	summarise(Emissions = sum(Emissions))


# Create png file and plot

png("plot1.png", width = 480, height = 480)

Emission_Plot <- barplot(
	height = emis$Emissions/(10^6),  # scaling to millions
	
	names.arg = emis$year,
	
	main = "Total PM2.5 in the US by Year",
	
	xlab = "Year",
	
	ylab = "PM2.5 Emissions (in millions of tons)",
	
	ylim = c(0, 10),
	
	col  = c( "blue" , "darkviolet" , "seagreen" , "firebrick"  )
	
)

text( x = Emission_Plot, y = emis$Emissions/(10^6), label = format(emis$Emissions/(10^6),nsmall = 2, digits = 2), pos = 3)


dev.off()








