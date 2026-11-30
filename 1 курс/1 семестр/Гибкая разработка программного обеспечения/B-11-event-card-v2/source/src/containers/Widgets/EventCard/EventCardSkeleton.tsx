import { Box, Card, CardContent, Skeleton, Typography } from "@mui/material";

import styles from "./EventCard.module.scss";

const EventCardSkeleton = () => (
  <Card
    className={`${styles.eventCard} ${styles.skeletonCard}`}
    aria-hidden="true"
  >
    <CardContent className={styles.cardContent}>
      <Box className={styles.header}>
        <Typography component="div" variant="h6" className={styles.title}>
          <Skeleton width="90%" />
          <Skeleton width="65%" />
        </Typography>
        <Skeleton variant="rounded" width={110} height={24} />
      </Box>
      <Box className={styles.metadata}>
        <Box className={styles.dateTime}>
          <Typography component="div" variant="body2">
            <Skeleton />
          </Typography>
          <Typography component="div" variant="body2">
            <Skeleton />
          </Typography>
        </Box>
        <Typography component="div" variant="body2" className={styles.location}>
          <Skeleton width="95%" />
          <Skeleton width="70%" />
        </Typography>
      </Box>
      <Box className={styles.sections}>
        <Skeleton variant="rounded" width="45%" height={24} />
        <Skeleton variant="rounded" width="40%" height={24} />
      </Box>
      <Box className={styles.footer}>
        <Skeleton variant="text" width={80} className={styles.details} />
      </Box>
    </CardContent>
  </Card>
);

export default EventCardSkeleton;
