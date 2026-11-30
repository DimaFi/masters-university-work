import { useId } from "react";
import {
  Card,
  CardActionArea,
  CardContent,
  Typography,
  Chip,
  Box,
} from "@mui/material";
import { generatePath, Link } from "react-router-dom";

import { eventTypeMap } from "@/constants/events.ts";
import PATHS from "@/constants/paths";
import type { IEvent } from "@/interfaces/eventInterface";

import styles from "./EventCard.module.scss";

type EventCardProps = {
  event: IEvent;
  status?: string;
};

const MAX_VISIBLE_SECTIONS = 3;

const EventCard = ({ event, status }: EventCardProps) => {
  const titleId = useId();
  const visibleSections = event.sections.slice(0, MAX_VISIBLE_SECTIONS);
  const hiddenSections = event.sections.slice(MAX_VISIBLE_SECTIONS);

  return (
    <Card className={styles.eventCard}>
      <CardActionArea
        component={Link}
        to={generatePath(PATHS.EVENT, { eventId: event.id })}
        aria-labelledby={titleId}
        className={styles.cardActionArea}
      >
        <CardContent className={styles.cardContent}>
          <Box className={styles.header}>
            <Typography
              id={titleId}
              variant="h6"
              component="h3"
              title={event.name}
              className={styles.title}
            >
              {event.name}
            </Typography>
            <Chip
              label={eventTypeMap[event.type]}
              size="small"
              variant="outlined"
              className={styles.typeChip}
            />
          </Box>
          <Box className={styles.metadata}>
            <Box className={styles.dateTime}>
              <Typography variant="body2" color="text.secondary">
                Дата: {event.date}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Время: {event.time}
              </Typography>
            </Box>
            <Typography
              variant="body2"
              color="text.secondary"
              title={event.location}
              className={styles.location}
            >
              Место: {event.location}
            </Typography>
          </Box>
          <Box className={styles.sections}>
            {visibleSections.map((section) => (
              <Chip
                key={section}
                label={section}
                title={section}
                size="small"
                className={styles.sectionChip}
              />
            ))}
            {hiddenSections.length > 0 && (
              <Chip
                label={`+${hiddenSections.length}`}
                title={hiddenSections.join(", ")}
                aria-label={`Ещё секций: ${hiddenSections.length}`}
                size="small"
                variant="outlined"
              />
            )}
          </Box>
          <Box className={styles.footer}>
            {status && (
              <Chip
                label={status}
                title={status}
                size="small"
                variant="outlined"
                className={styles.statusChip}
              />
            )}
            <Typography
              component="span"
              variant="body2"
              color="primary"
              className={styles.details}
            >
              Подробнее
            </Typography>
          </Box>
        </CardContent>
      </CardActionArea>
    </Card>
  );
};

export default EventCard;
