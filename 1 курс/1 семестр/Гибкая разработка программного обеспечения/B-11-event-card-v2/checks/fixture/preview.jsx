import { useState } from "react";
import { Box, Button, Grid, Typography } from "@mui/material";
import { createRoot } from "react-dom/client";
import { BrowserRouter, useLocation } from "react-router-dom";

import { mockEvents } from "@/constants/mockData";
import EventCard from "@/containers/Widgets/EventCard/EventCard";
import EventCardSkeleton from "@/containers/Widgets/EventCard/EventCardSkeleton";
import pageStyles from "@/containers/pages/Events/EventsPage.module.scss";
import "@/styles/global.scss";

const base = mockEvents[0];
const fixtures = [
  { key: "normal", event: base },
  {
    key: "long",
    event: {
      ...base,
      id: "long",
      name: "Международная научно-практическая конференция по современным технологиям и междисциплинарным исследованиям ".repeat(
        4,
      ),
      location:
        "Очень длинный адрес научного центра, корпус исследовательских лабораторий, конференц-зал имени выдающегося учёного ".repeat(
          5,
        ),
    },
  },
  {
    key: "many",
    event: {
      ...base,
      id: "many",
      name: "Двенадцать секций",
      sections: Array.from(
        { length: 12 },
        (_, i) =>
          `Секция ${i + 1}: ${"Междисциплинарные исследования ".repeat(3)}`,
      ),
    },
  },
  {
    key: "empty",
    event: {
      ...base,
      id: "empty",
      name: "Мероприятие без секций",
      sections: [],
    },
  },
  {
    key: "closed",
    event: { ...base, id: "closed", name: "Регистрация закрыта" },
    status: "Регистрация закрыта",
  },
  {
    key: "past",
    event: { ...base, id: "past", name: "Прошедшее мероприятие" },
    status: "Мероприятие прошло",
  },
  {
    key: "unbroken",
    event: {
      ...base,
      id: "unbroken",
      name: "НазваниеБезПробелов".repeat(25),
      location: "АдресБезПробелов".repeat(35),
      sections: Array.from(
        { length: 12 },
        (_, i) => `Секция${i}${"БезПробелов".repeat(25)}`,
      ),
    },
    status: "ДлинныйСтатусБезПробелов".repeat(15),
  },
  {
    key: "thousand",
    event: {
      ...base,
      id: "thousand",
      name: "Тысяча секций",
      sections: Array.from({ length: 1000 }, (_, i) => `Направление ${i + 1}`),
    },
  },
  {
    key: "three",
    event: {
      ...base,
      id: "three",
      name: "Ровно три секции",
      sections: ["Первая", "Вторая", "Третья"],
    },
  },
];

const Preview = () => {
  const [loaded, setLoaded] = useState(false);
  const location = useLocation();

  return (
    <Box className={pageStyles.pageContainer}>
      <Typography variant="h4" component="h1" gutterBottom>
        Карточка мероприятия v2
      </Typography>
      <Box data-testid="path">{location.pathname}</Box>
      <Grid container spacing={3}>
        {fixtures.map(({ key, event, status }) => (
          <Grid
            size={{ xs: 12, sm: 6, md: 4, lg: 4 }}
            key={key}
            data-scenario={key}
          >
            <EventCard event={event} status={status} />
          </Grid>
        ))}
        <Grid size={{ xs: 12, sm: 6, md: 4, lg: 4 }} data-scenario="skeleton">
          {loaded ? <EventCard event={base} /> : <EventCardSkeleton />}
        </Grid>
      </Grid>
      <Button onClick={() => setLoaded(!loaded)}>Заменить skeleton</Button>
    </Box>
  );
};

createRoot(document.getElementById("root")).render(
  <BrowserRouter>
    <Preview />
  </BrowserRouter>,
);
