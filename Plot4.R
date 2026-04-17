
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

SCC_Coal <- SCC %>%
	filter(grepl(pattern = "Coal|coal", x = EI.Sector)) %>%
	select(SCC, EI.Sector)

NEI_Coal <- subset(x = NEI, SCC %in% SCC_Coal$SCC)

NEI_Coal_EI.Sector <- left_join(NEI_Coal, SCC_Coal, by = join_by(SCC == SCC))

Yearly_Coal_Emissions <- NEI_Coal_EI.Sector %>%
	group_by(year, EI.Sector) %>%
	mutate(EI.Sector = gsub(pattern = "Fuel Comb - ", replacement = "", x = EI.Sector)) %>%
	mutate(EI.Sector = gsub(pattern = " - Coal", replacement = "", x = EI.Sector)) %>%
	summarise(total_emissions = sum(Emissions), .groups = 'drop_last')


png("plot4.png", width = 480, height = 480)

q <- ggplot(data = Yearly_Coal_Emissions, aes(x = factor(year), y = total_emissions/1000, fill = EI.Sector)) +
	geom_bar(position = "stack",stat = "identity")+
	xlab("Year")+
	ylab(expression("Coal Combustion Emissions (10"^3* " tons)"))+
	ylim(0,700)+
	labs(title = "Sourced Coal Combustion Emissions by Year")+
	theme(plot.margin = margin(t=20,r = 20,b=20,l=20,unit="pt"),plot.title = element_text(hjust = 0.5), legend.position = "bottom", legend.title = element_blank())+
	scale_x_discrete(breaks = Yearly_Coal_Emissions$year)+
	stat_summary(fun = 'sum', geom = 'text', aes(label = round(after_stat(y),0), group = Yearly_Coal_Emissions$year), vjust = -1)+
	scale_fill_manual(values=c("yellow", "lightblue", "green"))

print(q)

dev.off()


